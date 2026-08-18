# TEDS-D Residential Co-Use Analysis

Does the association between **opioid–stimulant co-use** and **treatment completion**
differ between **short-term** and **long-term residential** substance use treatment?

Analysis of the SAMHSA Treatment Episode Data Set – Discharges (**TEDS-D**), pooled
across **2016–2023**, restricted to adults (18+) whose primary substance is an opioid.

## Research question

Among adults in residential treatment for a primary opioid use disorder, is the
relationship between co-occurring stimulant use and successful treatment completion
modified by treatment setting duration — short-term residential (`SERVICES = 4`, ≤30 days)
versus long-term residential (`SERVICES = 5`, >30 days)?

Co-use groups are opioid only (reference), opioid + cocaine, opioid + methamphetamine,
and opioid + other stimulants.

## Data — not included in this repository

The raw TEDS-D public use files are **not distributed here**. They are public and must be
downloaded from SAMHSA before the notebook can run:

> **https://www.datafiles.samhsa.gov/** → Treatment Episode Data Set: Discharges (TEDS-D)

Download all eight annual CSVs and place them in `data/raw/`. The notebook expects these
exact file names:

| File | Records |
|---|---:|
| `tedsd_puf_2016.csv` | 1,458,045 |
| `tedsd_puf_2017.csv` | 1,661,207 |
| `tedsd_puf_2018.csv` | 1,666,366 |
| `tedsd_puf_2019.csv` | 1,722,503 |
| `tedsd_puf_2020.csv` | 1,391,393 |
| `tedsd_puf_2021.csv` | 1,351,748 |
| `tedsd_puf_2022.csv` | 1,394,138 |
| `tedsd_puf_2023 5.csv` | 1,474,025 |
| **Pooled total** | **12,119,425** |

Note the 2023 file name contains a space and a trailing `5` (`tedsd_puf_2023 5.csv`) — this
is how SAMHSA's download is named, and Chunk 02 reads it by that literal path. The eight
files total roughly 4.2 GB on disk.

**Chunk 02 must report `Pooled dataset shape: 12,119,425 rows × 80 cols`.** If it does not,
a source file is missing, truncated, or a different vintage, and the downstream Ns will not
match those reported in the manuscript.

Sample flow from the pooled file to the modeling samples:

```
12,119,425  pooled TEDS-D discharge records, 2016–2023
             ↓  adults 18+, primary opioid (SUB1 ∈ {5,6,7}), residential (SERVICES ∈ {4,5}),
                non-missing REASON, complete cases on all covariates, non-territory
   459,031  full analytic sample (all discharge REASON codes retained)
             ↓  exclude competing events: transferred (4), incarcerated (5), death (6)
   371,335  primary modeling sample (COMPLETED_CLEAN)
```

Codebook and analysis checklist: see [`docs/`](docs/).

## How to run

1. Install the Python environment (see **Software** below):
   ```
   python3 -m venv .venv && source .venv/bin/activate
   pip install -r requirements.txt
   ```
2. Install R and the `car` package (needed only for the GVIF check in Chunk 14):
   ```
   Rscript -e 'install.packages("car", repos="https://cloud.r-project.org")'
   ```
3. Download the eight TEDS-D CSVs into `data/raw/` (see **Data** above).
4. Open `teds_d_residential_analysis.ipynb` and choose **Restart Kernel and Run All Cells**.

The notebook is written to run **top to bottom in a single pass**. Chunks share state
through the kernel (`df`, the fitted models, the formula strings), so cells must be run in
order and cannot be run individually from a fresh kernel. Launch Jupyter from the
repository root — all paths in the notebook are relative to it.

### Runtime

A full **Restart & Run All** takes roughly **45–90 minutes** on a modern laptop. The bulk of
that is concentrated in a handful of chunks:

| Chunk | Cost |
|---|---|
| 02 — raw load | parses ~4.2 GB of CSV, including a single 2.2 GB file; usually the single longest step |
| 17 — MICE | 20 multiply-imputed datasets |
| 23 — interaction sensitivity suite | six model specifications |
| 29 — transfer bounds / tipping point | ~4 min measured (42 model fits) |
| 29b — corrected tipping point | ~4–5 min measured (480 fits, ~10 s per grid point) |

Peak memory is driven by Chunk 02; allow ~16 GB of RAM. If `Rscript` is not on `PATH`,
Chunk 14 reports a non-zero return code and skips the GVIF export — every other chunk still
runs, and Chunk 27 falls back to the committed `gvif_results_residential.csv`.

## Software

Versions used for the published run, as reported by the environment-capture cell
(Chunk 01b):

| | Version |
|---|---|
| Python | 3.12.6 |
| pandas | 2.3.3 |
| numpy | 2.4.0 |
| statsmodels | 0.14.6 |
| scipy | 1.16.3 |
| scikit-learn | 1.8.0 |
| matplotlib | 3.10.8 |
| patsy | 1.0.2 |
| openpyxl | 3.1.5 |
| pyarrow | 22.0.0 |
| missingno | 0.5.2 |
| **R** | **4.5.2 (2025-10-31)** |
| **car** (R) | **3.1.5** |

R is not pip-installable and must be installed separately; see `requirements.txt`.

Chunk 01b re-prints all of the above at run time, and Chunk 01c records the source file
sizes and modification dates, so any environment or data drift is visible in the notebook's
own output.

## Repository structure

```
teds_d_residential_analysis.ipynb   Full analysis pipeline (39 cells, run top to bottom)
requirements.txt                    Pinned Python dependencies + R dependency note
docs/                               TEDS-D codebook + analysis checklist
outputs/
  tables/                           Result tables (Table 1, models, sensitivity analyses)
  figures/                          (git-ignored) figure exports, .png + .tiff at 300 dpi
  analytic_sample_residential.parquet   Cleaned analytic sample
data/                               (git-ignored) place the raw SAMHSA CSVs in data/raw/
```

**Everything in `outputs/` is generated by the notebook** — no file there is hand-edited,
and a full run regenerates all of it.

Figure exports (`outputs/figures/`, ~877 MB) are git-ignored to keep the repository small;
every figure is also rendered inline in the notebook and is recreated by a full run.

## Analysis pipeline

The notebook runs as a sequence of numbered chunks:

| Chunks | Purpose |
|---|---|
| 01, 01b, 01c | Setup, environment capture, data provenance |
| 02–04 | Raw load and concatenation, cross-year code harmonization, age + primary-substance restriction |
| 05–09 | Co-use group construction, residential restriction and duration, complete-case exclusions, outcome definitions, covariate coding |
| 10–11 | Table 1, pre-model gate visuals |
| 12–13 | Model 1 (unadjusted), Model 2 (fully adjusted main effects) |
| 14 | GVIF collinearity check (via R `car`) |
| 15–16 | Model 3 (co-use × duration interaction), temporal interaction model |
| 17–23 | Sensitivity analyses — missing data / MICE, balanced panel + state fixed effects, SUB3 expansion, regional stratification, extended covariates, temporal specification, interaction robustness suite |
| 24–28 | All-inclusive outcome on the full sample, temporal specification refits, structural break, GVIF figure, competing-event distribution diagnostic |
| 29, 29b | Transfer-coding extreme bounds and tipping-point analysis (29b supersedes 29's standard errors) |

All models use cluster-robust standard errors on `STFIPS` (state), reflecting
episode-level clustering within states.

## Notes

- TEDS-D is de-identified public data; no protected health information is contained in this
  repository.
- TEDS-D records **discharge episodes, not people** — the public use file carries no
  person-level identifier, so repeat episodes by the same individual cannot be linked.
- `numpy` and Python random seeds are fixed in Chunk 01; the imputation draws in Chunk 29b
  use an explicit seed sequence, so results are reproducible run to run.
