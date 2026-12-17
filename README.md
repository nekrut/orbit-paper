# Verifiable Agentic Science on Public Infrastructure

Companion repository for **"Verifiable Agentic Science on Public Infrastructure"**, containing manuscript sources, figure-generation scripts, figure source data, verbatim agent prompts, standalone Galaxy User-Defined Tool (`GalaxyUserTool`) YAML specifications, and direct links to every public UseGalaxy.org execution record.

Entry point for running agents on public Galaxy cyberinfrastructure: **[https://galaxyproject.org/agents/](https://galaxyproject.org/agents/)** ([Orbit desktop workbench](https://galaxyproject.org/agents/orbit/) · [CLI plugins & skills](https://galaxyproject.org/agents/)).

---

## Live Public UseGalaxy.org Artifacts (All 7 Manuscript Studies)

Every history, workflow, workflow invocation, dataset collection, and interactive Galaxy Page below is publicly accessible on [UseGalaxy.org](https://usegalaxy.org) without login or special account privileges.

| Investigation | Public Galaxy Histories | Workflows & Invocations | Interactive Galaxy Pages & Companion Code |
|---|---|---|---|
| **1. *Bacillus cereus* enterotoxin RNA-seq** (Vyklická et al., `PRJEB86181` + 30-agent divergence benchmark) | • [Primary Kallisto/DESeq2 replication](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b59549f5524d3906f3) (HIDs 66, 106, 148, 175, 188, 192)<br>• [Initial HISAT2/featureCounts comparison](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b5d979c5818e07f6ad) | • [Validated Kallisto + DESeq2 workflow](https://usegalaxy.org/published/workflow?id=ea7670a8c3fa3562) | • [Published Galaxy Page report](https://usegalaxy.org/published/page?id=93fcddc692e0986f)<br>• 30-agent decision matrix: [`manuscript/figures/data/bacillus/`](manuscript/figures/data/bacillus) |
| **2. Mouse somatosensory cortex spatial transcriptomics** (Sun et al. TISSUE; Miao et al. *Paper2Agent*, Zenodo `8259942`) | • [1,000-cell tutorial reproduction](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b596a6dfeaa66d7b35)<br>• [Full 5,613-cell Dataset 15 evaluation](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b5e19946d9d8770575) | • [Single-gene prediction workflow](https://usegalaxy.org/published/workflow?id=fde4525ee8a0c99f) ([invocation trace](https://usegalaxy.org/workflows/invocations/7e806872876f7fb0))<br>• [33-gene 10-fold CV workflow](https://usegalaxy.org/published/workflow?id=63012fffa29eb7bb) | • [Tutorial reproduction Page](https://usegalaxy.org/published/page?id=14ebc62e2d1afb49)<br>• [33-gene evaluation Page](https://usegalaxy.org/published/page?id=787090c6bb87743a)<br>• Repo: [`nekrut/spatTrOrbit`](https://github.com/nekrut/spatTrOrbit) · UDTs: [`udts/spatial_tissue/`](udts/spatial_tissue) |
| **3. *Aspergillus fumigatus* azole time-course RNA-seq** (Hokken et al., `PRJNA482512`, 30 libraries) | • [30-sample time-course reconstruction](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b5a5cd735af575e8f5) (pairwise fits HIDs 953–959; pooled model HIDs 961 & 4423) | • [60-step Workflow Foundry pipeline](https://usegalaxy.org/published/workflow?id=b3638784a5d2aa43)<br>• [Completed 224-job invocation](https://usegalaxy.org/workflows/invocations/b4346d545fb2b437) | • UDT specs (`go_hypergeometric_enrichment`, `two_way_set_overlap_venn`, `go_term_redundancy_reduce`): [`udts/afumigatus_hokken/`](udts/afumigatus_hokken) |
| **4. *Anopheles gambiae* infection chromatin & RNA-seq** (Ruiz et al., `GSE152924`) | • [Primary ATAC-seq peak calling & cross-fit](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b5e87b8ac73fb252a5)<br>• [Raw ATAC input/QC collections](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b57c33c7b295ddf477)<br>• [Companion RNA-seq quantification](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b51645d526a9bd48d6) | • [ATAC-seq peak-calling workflow](https://usegalaxy.org/published/workflow?id=32f57ede003070c3)<br>• [ATAC-seq + `either_frac` shared-peaks workflow](https://usegalaxy.org/published/workflow?id=6c3ed747eba652a6) | • UDT specs & cross-fit job provenance: [`udts/agambiae_ruiz/`](udts/agambiae_ruiz)<br>• Comparison tables: [`manuscript/figures/data/brc/`](manuscript/figures/data/brc) |
| **5. *Aedes aegypti* midgut single-cell atlas** (Wang et al., `SRR26591148`–`49`) | • [STARsolo + DropletUtils + Scanpy + pseudobulk edgeR history](https://usegalaxy.org/u/scottcain/h/wang-aaegypti-scrna-seq-veupathdb-annotation-rerun) | — | • [Published Galaxy Page cell-atlas report](https://usegalaxy.org/u/scottcain/p/wang-2024-aaegypti-midgut-scrna-seq-reanalysis) |
| **6. *Plasmodium vivax* structure-aware VIR phylogenomics** (PvP01, PvW1, PvPAM; 2,592 proteins) | • [GPU/CPU ProstT5 + Foldseek + FoldMason + synteny history](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b5c0a92f1d9b046fdd) | — | • Repo: [`nekrut/phist`](https://github.com/nekrut/phist) · All 10 UDT specs: [`udts/pvivax_phist/`](udts/pvivax_phist)<br>• Container: `quay.io/nekrut/foldmason-prostt5:4.dd3c235-cpu`<br>• Cluster summary: [`manuscript/figures/data/vir/`](manuscript/figures/data/vir) |
| **7. 42-cohort pathogen molecular-clock benchmark** (ChronAeon across 37 BEAST publications) | • [Input harvesting & 42-cohort collection prep](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b5c7c1fd5515b95301) (HID 7 XMLs `e2f9a561d7c485b5`, HID 8 FASTAs `25b287f1e09c05f2`, HID 9 dates `73f4b0a869dae7a4`)<br>• [End-to-end dating & diagnostics](https://usegalaxy.org/histories/view?id=bbd44e69cb8906b55342b6485eac77f7) (HID 397 JSONs `eacb6fa1da5e5cbe`, HID 569 plots `c2c3f23ed16816c8`)<br>• [42 original BEAST XML tarball](https://usegalaxy.org/datasets/f9cad7b01a472135e65a92a49dc98cbe/display?to_ext=tar.gz) ([dataset record](https://usegalaxy.org/datasets/f9cad7b01a472135e65a92a49dc98cbe)) | — | • [Published Galaxy Page concordance notebook](https://usegalaxy.org/published/page?id=feee8a2c33d4f9e1)<br>• Repo: [`veg/chronaeon`](https://github.com/veg/chronaeon) · UDT specs: [`udts/chronaeon/`](udts/chronaeon)<br>• Verbatim prompts: [`manuscript/prompts/`](manuscript/prompts)<br>• Comparator table: [`manuscript/figures/data/chronaeon/`](manuscript/figures/data/chronaeon) |

---

## Core Open-Source Platform Repositories

- **Galaxy MCP Server (`galaxy-mcp`):** [https://github.com/galaxyproject/galaxy-mcp](https://github.com/galaxyproject/galaxy-mcp)
- **Orbit Workbench & Loom Runtime:** [https://github.com/galaxyproject/loom](https://github.com/galaxyproject/loom)
- **Galaxy Workflow Foundry (`gxwf-foundry`):** [https://github.com/galaxyproject/foundry](https://github.com/galaxyproject/foundry)
- **BRC-Analytics Portal:** [https://brc-analytics.org](https://brc-analytics.org) ([https://github.com/galaxyproject/brc-analytics](https://github.com/galaxyproject/brc-analytics))
- **Galactic Skills & Universal Agentic Plugins:** [https://github.com/galaxyproject/galaxy-skills](https://github.com/galaxyproject/galaxy-skills) · [https://github.com/galaxyproject/agentic-plugins](https://github.com/galaxyproject/agentic-plugins)

---

## Repository Contents

| Path | Contents |
|---|---|
| [`manuscript/`](manuscript) | Manuscript LaTeX source (`manuscript_nmeth.tex`), bibliography (`references.bib`), figure scripts, and source tables |
| [`manuscript/figures/`](manuscript/figures) | Figure-generation scripts and tabular source data (`manuscript/figures/data/{bacillus,brc,chronaeon,spatial,vir}`) |
| [`manuscript/prompts/`](manuscript/prompts) | Verbatim prompts driving the two-stage 42-cohort BEAST XML harvesting and ChronAeon analysis (`prompt.md`, `prompt-galaxy.md`, `prompt-galaxy-analysis.md`) |
| [`udts/`](udts) | Standalone `GalaxyUserTool` YAML definitions and public job provenance for all 22 custom User-Defined Tools across the manuscript |
| [`bacillus-rnaseq-run/`](bacillus-rnaseq-run) | Local autonomous CLI execution scripts and logs from the *B. cereus* multi-agent divergence benchmark |

### Archival Preliminary Pilot (*Candida auris* 8-Model Exploration)

[`runs/`](runs), [`orbit_llm_reanalysis_report.md`](orbit_llm_reanalysis_report.md), and [`GALAXY_HISTORIES.md`](GALAXY_HISTORIES.md) preserve an early June 2026 pilot comparing eight models on *Candida auris* RNA-seq (`PRJNA904261`, Santana et al. 2023) that motivated Orbit's runtime design (#215–#220 in `galaxyproject/loom`). Those pilot working histories in `GALAXY_HISTORIES.md` are not part of the seven manuscript studies and remain private owner-account working copies; all manuscript histories are listed in the public table above.
