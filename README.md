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

## Data

- **Source:** [SAMHSA TEDS-D Public Use Files](https://www.datafiles.samhsa.gov/), 2016–2023 (8 annual files).
- Raw CSVs (~3.9 GB) are **not** included in this repo — they are public and can be
  re-downloaded from SAMHSA. Place them under `data/raw/` to reproduce.
- Codebook: see [`docs/`](docs/).

## Repository structure

```
teds_d_residential_analysis.ipynb   Full analysis pipeline (30 cells, run top-to-bottom)
docs/                               TEDS-D codebook + analysis checklist
outputs/
  tables/                          Result tables (Table 1, models, sensitivity analyses)
  analytic_sample_residential.parquet   Cleaned analytic sample
data/                              (git-ignored) place raw SAMHSA CSVs in data/raw/
```

> Figure exports (`outputs/figures/`) are git-ignored to keep the repo small; all
> figures are also rendered inline in the notebook.

## Analysis pipeline

The notebook runs as a sequence of numbered "chunks":

1. Setup — libraries, seeds, paths, constants
2. Raw data load + concatenation of all 8 PUF files (with per-year code harmonization)
3. Variable cross-walk — verify consistent code meanings across years
4. Age + primary-substance restriction (adults, primary opioid)
5–8. Co-use group construction, duration stratification, completion outcomes
10. Table 1 (sample characteristics)
13. Primary models (M1 / M2)
15. Within-duration odds ratios (Table 3)
17–23. Sensitivity analyses — missing-data / MICE, balanced panel, state fixed effects,
   regional stratification, extended covariates, interaction robustness, GVIF

## Reproducing

1. Download the 8 TEDS-D PUF CSVs (2016–2023) from SAMHSA into `data/raw/`.
2. Open `teds_d_residential_analysis.ipynb` and run all cells in order.

**Environment:** Python 3 with `pandas`, `numpy`, `statsmodels`, `matplotlib`,
`seaborn`, and `pyarrow`.

## Notes

- TEDS-D is de-identified public data; no protected health information is contained
  in this repository.
