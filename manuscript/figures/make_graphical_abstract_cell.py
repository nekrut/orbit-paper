#!/usr/bin/env python3
"""Generate Cell Press Graphical Abstract (1200x1200 square, Google Drawings style)."""

import pathlib
import subprocess
import sys

sys.path.insert(0, "/Users/anton/git/writing/papers/scripts")
from diagram_template import GDRAW_PALETTE, GDrawCanvas, INK

OUT_DIR = pathlib.Path("/Users/anton/git/orbit-paper/manuscript/figures")


def build_graphical_abstract() -> str:
    c = GDrawCanvas(
        width=1200,
        height=1200,
        prefix="ga",
        aria_label="Verifiable Agentic Science on Public Infrastructure Graphical Abstract",
    )

    # Top title on pure white canvas
    c.label(600, 48, "Verifiable Agentic Science on Public Infrastructure", size=31, weight=700)
    c.label(600, 82, "Open execution and automatic provenance for biological data analysis", size=18, weight=400)

    # ------------------------------------------------------------------
    # BAND 1 (TOP): THE PROBLEM — Soft Coral
    # ------------------------------------------------------------------
    coral = GDRAW_PALETTE["coral"]
    c.container(50, 108, 1100, 232, coral["outer"], rx=12)
    c.label(600, 148, "Private Agentic Runs Break Reproducibility", size=22, weight=700)

    p1_y, p1_h, p1_w = 176, 132, 300
    x1a, x1b, x1c = 86, 450, 814
    c.pill(x1a, p1_y, p1_w, p1_h, coral["inner"], "30 Unassisted Agents", "18 conflicting pipelines", size1=19, weight1=600, size2=16.5)
    c.pill(x1b, p1_y, p1_w, p1_h, coral["inner"], "26 Untracked Scripts", "Private files vanish", size1=19, weight1=600, size2=16.5)
    c.pill(x1c, p1_y, p1_w, p1_h, coral["inner"], "Static Opaque Figures", "Hidden paper errors", size1=19, weight1=600, size2=16.5)

    # Horizontal arrows between problem pills (zero crossings)
    mid_y1 = p1_y + p1_h / 2
    c.arrow(x1a + p1_w + 6, mid_y1, x1b - 8, mid_y1, sw=2.8)
    c.arrow(x1b + p1_w + 6, mid_y1, x1c - 8, mid_y1, sw=2.8)

    # Transition arrow down to Band 2
    c.arrow(600, 344, 600, 404, sw=3.2)
    c.label(624, 381, "Move agent execution onto public compute", size=16.5, weight=600, anchor="start")

    # ------------------------------------------------------------------
    # BAND 2 (MIDDLE): PUBLIC EXECUTION LAYER — Sky Blue
    # ------------------------------------------------------------------
    sky = GDRAW_PALETTE["sky"]
    c.container(50, 412, 1100, 342, sky["outer"], rx=12)
    c.label(600, 452, "The Galactic Plane: Open Compute and Automatic Provenance", size=22, weight=700)

    # Two agent entry points
    p2_y, p2_h, p2_w = 478, 102, 460
    x2l, x2r = 100, 640
    c.pill(x2l, p2_y, p2_w, p2_h, sky["inner"], "Any Coding Agent", "Open plugins and curated skills", size1=19, weight1=600, size2=16.5)
    c.pill(x2r, p2_y, p2_w, p2_h, sky["inner"], "Orbit Desktop Workbench", "Execution guard and live notebook", size1=19, weight1=600, size2=16.5)

    # Vertical arrows down into shared Galaxy + national supercomputer core
    c.arrow(x2l + p2_w / 2, p2_y + p2_h + 4, x2l + p2_w / 2, 624, sw=2.8)
    c.arrow(x2r + p2_w / 2, p2_y + p2_h + 4, x2r + p2_w / 2, 624, sw=2.8)

    # Shared public core pill
    c.pill(
        100, 630, 1000, 98,
        sky["inner"],
        "UseGalaxy & Free National Supercomputers (CPU + GPU)",
        "Vetted workflows, containerized tools, and permanent histories",
        size1=20, weight1=700, size2=16.5,
    )

    # Three clean parallel vertical arrows down to Band 3 (aligned with Band 3 pill centers)
    c.arrow(236, 758, 236, 816, sw=2.8)
    c.arrow(600, 758, 600, 816, sw=2.8)
    c.arrow(964, 758, 964, 816, sw=2.8)

    # ------------------------------------------------------------------
    # BAND 3 (BOTTOM): VERIFIED BIOLOGICAL IMPACT — Sage Green
    # ------------------------------------------------------------------
    sage = GDRAW_PALETTE["sage"]
    c.container(50, 824, 1100, 336, sage["outer"], rx=12)
    c.label(600, 864, "Verifiable Audits & Discovery Across 48 Datasets (7 Studies)", size=22, weight=700)

    p3_y, p3_h, p3_w = 892, 152, 316
    x3a, x3b, x3c = 78, 442, 806
    c.pill(x3a, p3_y, p3_w, p3_h, sage["inner"], "Published Paper Audits", "Pooling, prefixes, 3x spatial fix", size1=19, weight1=600, size2=16)
    c.pill(x3b, p3_y, p3_w, p3_h, sage["inner"], "GPU Phylogenomics", "97% malaria VIRs in 20–21 folds", size1=19, weight1=600, size2=16)
    c.pill(x3c, p3_y, p3_w, p3_h, sage["inner"], "42 Pathogen Epidemics", "Dated in seconds vs. days", size1=19, weight1=600, size2=16)

    # Bottom availability bar (warm cream pill)
    cream = GDRAW_PALETTE["cream"]
    c.pill(
        130, 1072, 940, 62,
        cream["inner"],
        "Open source and ready to use today worldwide: galaxyproject.org/agents",
        size1=18, weight1=600,
    )

    return c.render()


def main() -> None:
    svg_text = build_graphical_abstract()
    svg_path = OUT_DIR / "graphical_abstract_cell.svg"
    png_path = OUT_DIR / "graphical_abstract_cell.png"
    pdf_path = OUT_DIR / "graphical_abstract_cell.pdf"

    svg_path.write_text(svg_text)
    # 1650x1650 px = 5.5 x 5.5 inches at 300 dpi (Cell Press Graphical Abstract standard, >= 1200x1200)
    subprocess.run(["rsvg-convert", "-w", "1650", "-h", "1650", str(svg_path), "-o", str(png_path)], check=True)
    # Vector PDF at exact 5.5 x 5.5 inches (396 x 396 pt)
    subprocess.run(["rsvg-convert", "-f", "pdf", "-w", "396", "-h", "396", str(svg_path), "-o", str(pdf_path)], check=True)
    print(f"Generated {svg_path}, {png_path}, {pdf_path}")


if __name__ == "__main__":
    main()
