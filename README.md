# MIMIC-IV Demo: SQL Analysis of Hospital Data

A personal project analysing a de-identified clinical database with PostgreSQL.
I built it to practise SQL (joins, aggregations, CTEs, window functions) on
realistic healthcare data as part of my Health Informatics studies.

> Status: in progress. 

## Dataset

- **Source:** MIMIC-IV Clinical Database Demo (version 2.2), PhysioNet
- **Size:** 100 patients, de-identified; free-text clinical notes are excluded
- **License:** Open Data Commons Open Database License v1.0
- **Link:** https://physionet.org/content/mimic-iv-demo/

The raw data is not included in this repository. See "How to reproduce" below.

**Citation:**
Johnson, A., Bulgarelli, L., Pollard, T., Horng, S., Celi, L. A., & Mark, R. (2023). MIMIC-IV Clinical Database Demo (version 2.2). PhysioNet. RRID:SCR_007345. https://doi.org/10.13026/dp1f-ex47

Pollard, T., Moody, B. E., Lehman, L., Gow, B., Fernandes, C., Xie, C., Johnson, A., Mark, R. G., & Heldt, T. (2026). PhysioNet as a global platform for biomedical research. Nature Health. https://doi.org/10.1038/s44360-026-00096-z. Available from: https://pmc.ncbi.nlm.nih.gov/articles/PMC13641116/

## Tools

PostgreSQL, SQL (psql), VS Code with SQLTools, Git/GitHub

## Project structure

    sql/
      01_create_tables.sql   -- creates schemas and tables
      02_load_data.sql       -- imports the CSV files
      03_analysis.sql        -- analysis queries
    data/                    -- not tracked; see below

## Database design

Tables used: `hosp.patients`, `hosp.admissions`, `hosp.diagnoses_icd`,
`hosp.d_icd_diagnoses`, `hosp.transfers`, `icu.icustays`.
`subject_id` identifies a patient and `hadm_id` a hospital stay.


## How to reproduce

1. Install PostgreSQL and create a database: `CREATE DATABASE mimiciv_demo;`
2. Download the demo from PhysioNet, unzip it, and place the `hosp` and `icu`
   folders in a `data/` folder in this repository.
3. Unzip the `.csv.gz` files you need (patients, admissions, diagnoses_icd,
   d_icd_diagnoses, transfers, icustays).
4. In psql, connect to `mimiciv_demo`, change into the repository folder with
   `\cd`, then run:

        \i sql/01_create_tables.sql
        \i sql/02_load_data.sql

## Questions analysed

1. Distribution and length of stay by admission type
2. Most common principal diagnoses
3. In-hospital mortality by age group
4. Length of stay with vs. without an ICU stay
5. ICU unit usage and stay length (mean vs. median)
6. 30-day readmissions
7. Time spent in each hospital unit
8. Most frequently admitted patients

## Findings



## Limitations

- Only 100 patients, so percentages are noisy and not generalisable.
- Dates are shifted by the dataset authors for privacy.
- `anchor_age` is the age in the patient's anchor year, not at admission.
- The readmission query is a simplification (it does not exclude planned
  admissions or deaths).
- This is a learning project; nothing here is medical advice.

## Next steps

- [Add visualisations]
- [Add data-quality checks]
