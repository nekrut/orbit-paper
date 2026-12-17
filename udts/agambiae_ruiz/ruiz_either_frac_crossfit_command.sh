# Verbatim executed command_line from public UseGalaxy.org job bbd44e69cb8906b516cf10b6962c7039 (tool_id: ruiz_either_frac_crossfit vNone)
set -euo pipefail

cat > either_frac_crossfit.py <<'PYEOF'
import sys
from collections import defaultdict

mg_i1_path, mg_i2_path, sg_i1_path, sg_i2_path = sys.argv[1:5]
grid_start = float(sys.argv[5])
grid_stop = float(sys.argv[6])
grid_step = float(sys.argv[7])
target_mg = int(float(sys.argv[8]))
target_sg = int(float(sys.argv[9]))


def read_bed(path):
    rows = []
    with open(path) as fh:
        for line in fh:
            if not line.strip():
                continue
            if line.startswith("#") or line.startswith("track") or line.startswith("browser"):
                continue
            p = line.rstrip("\n").split("\t")
            start = int(float(p[1]))
            end = int(float(p[2]))
            name = p[3] if len(p) > 3 else ""
            rows.append((p[0], start, end, end - start, name))
    return rows


def index_by_chrom(rows):
    by = defaultdict(list)
    for chrom, start, end, length, _name in rows:
        by[chrom].append((start, end, length))
    for chrom in by:
        by[chrom].sort()
    return by


def best_either_frac(query_rows, target_rows):
    """For each query peak, the best 'either fraction' against any overlapping
    target peak: max over overlaps of max(ov/len(query), ov/len(target))."""
    by = index_by_chrom(target_rows)
    vals = []
    for chrom, start, end, length, _name in query_rows:
        best = 0.0
        for tstart, tend, tlength in by.get(chrom, ()): 
            if tstart >= end:
                break
            if tend <= start:
                continue
            ov = min(end, tend) - max(start, tstart)
            if ov > 0:
                if length > 0 and ov / length > best:
                    best = ov / length
                if tlength > 0 and ov / tlength > best:
                    best = ov / tlength
        vals.append(best)
    return vals


def thresholds(start, stop, step):
    vals = []
    i = 0
    while True:
        v = round(start + i * step, 3)
        if v > stop + 1e-12:
            break
        vals.append(v)
        i += 1
    return vals


def curve_for_pair(rows_i1, rows_i2, grid):
    frac_i1 = best_either_frac(rows_i1, rows_i2)
    frac_i2 = best_either_frac(rows_i2, rows_i1)
    curve = []
    for thr in grid:
        count_i1 = sum(1 for v in frac_i1 if v >= thr)
        count_i2 = sum(1 for v in frac_i2 if v >= thr)
        curve.append((thr, count_i1 + count_i2, count_i1, count_i2))
    return curve


def best_fit(curve, target):
    return min(curve, key=lambda row: (abs(row[1] - target), row[0]))


def lookup_count(curve, thr):
    for row in curve:
        if abs(row[0] - thr) < 1e-12:
            return row
    raise KeyError(thr)


def err_pct(count, target):
    return 100.0 * abs(count - target) / target if target else 0.0


grid = thresholds(grid_start, grid_stop, grid_step)
mg_i1 = read_bed(mg_i1_path)
mg_i2 = read_bed(mg_i2_path)
sg_i1 = read_bed(sg_i1_path)
sg_i2 = read_bed(sg_i2_path)

curve_mg = curve_for_pair(mg_i1, mg_i2, grid)
curve_sg = curve_for_pair(sg_i1, sg_i2, grid)

best_mg = best_fit(curve_mg, target_mg)
best_sg = best_fit(curve_sg, target_sg)
sg_at_mg = lookup_count(curve_sg, best_mg[0])
mg_at_sg = lookup_count(curve_mg, best_sg[0])

with open("crossfit_curves.tsv", "w") as out:
    out.write("tissue\tthreshold\tshared_count\tshared_i1\tshared_i2\n")
    for tissue, curve in (("midgut", curve_mg), ("salivary_gland", curve_sg)):
        for thr, total, i1, i2 in curve:
            out.write(f"{tissue}\t{thr:.3f}\t{total}\t{i1}\t{i2}\n")

summary_rows = [
    ("midgut", best_mg, target_mg, "salivary_gland", sg_at_mg, target_sg),
    ("salivary_gland", best_sg, target_sg, "midgut", mg_at_sg, target_mg),
]
with open("crossfit_summary.tsv", "w") as out:
    out.write("fit_tissue\tbest_thr\tfit_count\tfit_target\tfit_err_pct\ttransfer_tissue\ttransfer_count\ttransfer_target\ttransfer_err_pct\n")
    for fit_tissue, fit_row, fit_target, transfer_tissue, transfer_row, transfer_target in summary_rows:
        out.write(
            f"{fit_tissue}\t{fit_row[0]:.3f}\t{fit_row[1]}\t{fit_target}\t{err_pct(fit_row[1], fit_target):.6f}\t"
            f"{transfer_tissue}\t{transfer_row[1]}\t{transfer_target}\t{err_pct(transfer_row[1], transfer_target):.6f}\n"
        )


def band(error):
    if error <= 5.0:
        return "supported"
    if error <= 10.0:
        return "inconclusive"
    return "not supported"

transfer_errors = [err_pct(sg_at_mg[1], target_sg), err_pct(mg_at_sg[1], target_mg)]
if all(e <= 5.0 for e in transfer_errors):
    overall = "TRANSFER SUPPORTED"
elif any(e > 10.0 for e in transfer_errors):
    overall = "TRANSFER NOT SUPPORTED"
else:
    overall = "TRANSFER INCONCLUSIVE"

with open("crossfit_report.md", "w") as out:
    out.write("# either_frac cross-tissue validation report\n\n")
    out.write("## Pre-registered interpretation bands\n\n")
    out.write("Primary endpoint: cross-applied count error, both directions, defined as `|transfer_count - published_total| / published_total`.\n\n")
    out.write("- Transfer supported: both directions <= 5% error.\n")
    out.write("- Inconclusive: either direction > 5% and <= 10% error.\n")
    out.write("- Transfer not supported: either direction > 10% error.\n")
    out.write("- Secondary endpoint: `|thr_MG - thr_SG|`, descriptive only.\n")
    out.write("- Both directions are reported regardless of outcome; no post-hoc band adjustment.\n")
    out.write("- The midgut-only best-fit threshold was effectively known in advance from the existing sweep table; the salivary-gland-only best-fit threshold and both transfer counts were the blind quantities.\n\n")
    out.write("## Summary\n\n")
    out.write("| Fit tissue | Best threshold | Fit count | Fit target | Fit error % | Transfer tissue | Transfer count | Transfer target | Transfer error % | Direction verdict |\n")
    out.write("| --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | ---: | --- |\n")
    for fit_tissue, fit_row, fit_target, transfer_tissue, transfer_row, transfer_target in summary_rows:
        terr = err_pct(transfer_row[1], transfer_target)
        out.write(
            f"| {fit_tissue} | {fit_row[0]:.3f} | {fit_row[1]} | {fit_target} | {err_pct(fit_row[1], fit_target):.6f} | "
            f"{transfer_tissue} | {transfer_row[1]} | {transfer_target} | {terr:.6f} | {band(terr)} |\n"
        )
    out.write("\n")
    out.write(f"Secondary endpoint: `|thr_MG - thr_SG| = {abs(best_mg[0] - best_sg[0]):.3f}`; prior joint fit threshold was 0.851.\n\n")
    out.write(f"Overall verdict: **{overall}**.\n")
PYEOF

python3 either_frac_crossfit.py \
  '/jetstream2/scratch/main/jobs/80232264/inputs/dataset_12fd3186-194b-41e4-aff6-5ed8aabe4748.dat' '/jetstream2/scratch/main/jobs/80232264/inputs/dataset_c75afcc8-da48-4361-b7fe-cd89fdc26674.dat' \
  '/jetstream2/scratch/main/jobs/80232264/inputs/dataset_f4ba35cd-9a4c-49fe-a2d0-54cf12ebbd85.dat' '/jetstream2/scratch/main/jobs/80232264/inputs/dataset_7ec943c0-4dc2-4a84-9946-083a77a8f93e.dat' \
  '0.7' '0.95' '0.001' \
  '43010' '68576'
