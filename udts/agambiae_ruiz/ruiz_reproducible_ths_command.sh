# Verbatim executed command_line from public UseGalaxy.org job bbd44e69cb8906b53a9fbf8270b8e917 (tool_id: ruiz_reproducible_ths vNone)
set -euo pipefail

python3 <<'PY'
from collections import defaultdict

mg1_path = '/jetstream2/scratch/main/jobs/79505383/inputs/dataset_f977c84c-f7d7-41d4-9aa4-4fcea8353624.dat'
mg2_path = '/jetstream2/scratch/main/jobs/79505383/inputs/dataset_7e87583a-74f5-421b-b7f1-1d2f66d2f927.dat'
sg1_path = '/jetstream2/scratch/main/jobs/79505383/inputs/dataset_94bc472f-4be2-4ef7-b4ad-4d4df2fccb05.dat'
sg2_path = '/jetstream2/scratch/main/jobs/79505383/inputs/dataset_8a17e779-dd84-4d89-bf31-969f9def0e64.dat'
recip = float('0.51')


def read_bed(path, label):
    rows = []
    with open(path) as fh:
        for i, line in enumerate(fh, 1):
            if not line.strip() or line.startswith('#'):
                continue
            f = line.rstrip('\n').split('\t')
            if len(f) < 3:
                continue
            chrom = f[0]
            start = int(float(f[1]))
            end = int(float(f[2]))
            if end <= start:
                continue
            rows.append({
                'chrom': chrom,
                'start': start,
                'end': end,
                'name': f[3] if len(f) > 3 else f'{label}_{len(rows)+1}',
                'score': f[4] if len(f) > 4 else '0',
                'line': line.rstrip('\n'),
                'label': label,
                'idx': len(rows) + 1,
            })
    rows.sort(key=lambda r: (r['chrom'], r['start'], r['end']))
    return rows


def by_chrom(rows):
    d = defaultdict(list)
    for r in rows:
        d[r['chrom']].append(r)
    return d


def ovlen(a, b):
    return max(0, min(a['end'], b['end']) - max(a['start'], b['start']))


def reciprocal_hit(a, b, frac):
    ov = ovlen(a, b)
    if ov <= 0:
        return False, ov, 0.0, 0.0
    fa = ov / (a['end'] - a['start'])
    fb = ov / (b['end'] - b['start'])
    return fa >= frac and fb >= frac, ov, fa, fb


def reproducible(a_rows, b_rows, tissue, frac):
    b_by = by_chrom(b_rows)
    intervals = []
    details = []
    a_hit = set()
    b_hit = set()
    pairs = 0
    for ai, a in enumerate(a_rows):
        blist = b_by.get(a['chrom'], [])
        # simple sweep over potentially overlapping same-chrom intervals
        for bi, b in enumerate(blist):
            if b['end'] <= a['start']:
                continue
            if b['start'] >= a['end']:
                break
            ok, ov, fa, fb = reciprocal_hit(a, b, frac)
            if ok:
                pairs += 1
                a_hit.add(a['idx'])
                b_hit.add(b['idx'])
                s = min(a['start'], b['start'])
                e = max(a['end'], b['end'])
                intervals.append((a['chrom'], s, e, a['name'], b['name'], ov, fa, fb))
                details.append((tissue, a['chrom'], a['start'], a['end'], a['name'], b['start'], b['end'], b['name'], ov, fa, fb, s, e))
    merged = merge_intervals([(c, s, e) for c, s, e, *_ in intervals])
    return merged, details, len(a_hit), len(b_hit), pairs


def merge_intervals(intervals):
    intervals = sorted(intervals)
    out = []
    for chrom, start, end in intervals:
        if not out or out[-1][0] != chrom or start > out[-1][2]:
            out.append([chrom, start, end])
        else:
            if end > out[-1][2]:
                out[-1][2] = end
    return [(c, s, e) for c, s, e in out]


def write_bed(path, intervals, prefix):
    with open(path, 'w') as out:
        for i, (chrom, start, end) in enumerate(intervals, 1):
            out.write(f'{chrom}\t{start}\t{end}\t{prefix}_{i}\t0\t.\n')


def compare_sets(a_intervals, b_intervals, frac):
    a_rows = [{'chrom': c, 'start': s, 'end': e, 'idx': i+1, 'name': f'MG_{i+1}'} for i, (c,s,e) in enumerate(a_intervals)]
    b_rows = [{'chrom': c, 'start': s, 'end': e, 'idx': i+1, 'name': f'SG_{i+1}'} for i, (c,s,e) in enumerate(b_intervals)]
    b_by = by_chrom(b_rows)
    common_intervals = []
    a_common = set()
    b_common = set()
    common_details = []
    for a in a_rows:
        for b in b_by.get(a['chrom'], []):
            if b['end'] <= a['start']:
                continue
            if b['start'] >= a['end']:
                break
            ok, ov, fa, fb = reciprocal_hit(a, b, frac)
            if ok:
                a_common.add(a['idx'])
                b_common.add(b['idx'])
                common_intervals.append((a['chrom'], min(a['start'], b['start']), max(a['end'], b['end'])))
                common_details.append(('common', a['chrom'], a['start'], a['end'], a['name'], b['start'], b['end'], b['name'], ov, fa, fb, min(a['start'], b['start']), max(a['end'], b['end'])))
    common = merge_intervals(common_intervals)
    mg_unique = [(r['chrom'], r['start'], r['end']) for r in a_rows if r['idx'] not in a_common]
    sg_unique = [(r['chrom'], r['start'], r['end']) for r in b_rows if r['idx'] not in b_common]
    return common, mg_unique, sg_unique, common_details, len(a_common), len(b_common)

mg1 = read_bed(mg1_path, 'MG_rep1')
mg2 = read_bed(mg2_path, 'MG_rep2')
sg1 = read_bed(sg1_path, 'SG_rep1')
sg2 = read_bed(sg2_path, 'SG_rep2')

mg_rep, mg_details, mg1_hits, mg2_hits, mg_pairs = reproducible(mg1, mg2, 'MG', recip)
sg_rep, sg_details, sg1_hits, sg2_hits, sg_pairs = reproducible(sg1, sg2, 'SG', recip)
common, mg_unique, sg_unique, common_details, mg_common_hits, sg_common_hits = compare_sets(mg_rep, sg_rep, recip)

write_bed('mg_reproducible_ths.bed', mg_rep, 'MG_reproducible_THS')
write_bed('sg_reproducible_ths.bed', sg_rep, 'SG_reproducible_THS')
write_bed('common_reproducible_ths.bed', common, 'Common_reproducible_THS')
write_bed('mg_unique_ths.bed', mg_unique, 'MG_unique_THS')
write_bed('sg_unique_ths.bed', sg_unique, 'SG_unique_THS')

with open('overlap_details.tsv', 'w') as out:
    out.write('comparison\tchrom\ta_start\ta_end\ta_name\tb_start\tb_end\tb_name\toverlap_bp\tfraction_a\tfraction_b\tunion_start\tunion_end\n')
    for row in mg_details + sg_details + common_details:
        out.write('\t'.join(map(str, row)) + '\n')

with open('summary.tsv', 'w') as out:
    out.write('metric\tvalue\n')
    vals = {
        'reciprocal_fraction': recip,
        'mg_rep1_input_peaks': len(mg1),
        'mg_rep2_input_peaks': len(mg2),
        'sg_rep1_input_peaks': len(sg1),
        'sg_rep2_input_peaks': len(sg2),
        'mg_reciprocal_pairs': mg_pairs,
        'mg_rep1_peaks_with_reciprocal_hit': mg1_hits,
        'mg_rep2_peaks_with_reciprocal_hit': mg2_hits,
        'mg_reproducible_merged_ths': len(mg_rep),
        'sg_reciprocal_pairs': sg_pairs,
        'sg_rep1_peaks_with_reciprocal_hit': sg1_hits,
        'sg_rep2_peaks_with_reciprocal_hit': sg2_hits,
        'sg_reproducible_merged_ths': len(sg_rep),
        'common_reciprocal_mg_ths': mg_common_hits,
        'common_reciprocal_sg_ths': sg_common_hits,
        'common_merged_ths': len(common),
        'mg_unique_ths': len(mg_unique),
        'sg_unique_ths': len(sg_unique),
    }
    for k, v in vals.items():
        out.write(f'{k}\t{v}\n')
PY
