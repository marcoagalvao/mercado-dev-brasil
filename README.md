# Software developer jobs in Brazil: pay and hiring, Northeast vs Southeast (2020–2026)

![BigQuery](https://img.shields.io/badge/BigQuery-SQL-4285F4?logo=googlebigquery&logoColor=white)
![Python](https://img.shields.io/badge/Python-pandas%20%7C%20matplotlib-3776AB?logo=python&logoColor=white)
![Data](https://img.shields.io/badge/data-Novo%20CAGED%202020--2026-2E7D32)

A case study in the Google Data Analytics capstone format (Ask, Prepare, Process, Analyze, Share, Act),
built with official Novo CAGED microdata in BigQuery (SQL), a small CSV extract and a Looker Studio dashboard.

**[Read the case study](https://www.marcogalvao.com.br/en/projects/mercado-dev-brasil)** · [Interactive dashboard](https://datastudio.google.com/reporting/ae381d09-905f-4c60-a5a4-c2bb4f675045) (may ask you to sign in to Google) · [Case summary in Portuguese](docs/case-portfolio.md) · [Cleaning decisions](docs/decisions.md)

> **Headline:** in 2025, a developer hired in São Paulo had a median starting salary of **R$ 7,500**.
> In Paraíba the median was **R$ 3,562**, less than half. The Northeast/Southeast pay ratio fell from **0.61 in 2020 to 0.52 in 2025**.

![Median hiring salary by place, 2020–2025](docs/img/salario_mediano_local.png)

![Net balance of developer jobs per year](docs/img/saldo_por_ano.png)

<sub>Charts drawn by [`scripts/charts.py`](scripts/charts.py) from the extracts in [`data/`](data/). Nominal R$, CBO 2124-05 + 3171-10.</sub>

**At a glance**

| | |
|---|---|
| Question | How much do developers earn when hired, where, and how the Northeast compares with the Southeast |
| Data | 297M rows of Novo CAGED (jan/2020 – apr/2026), filtered to 7 developer occupations (CBO) |
| Tools | BigQuery Sandbox (SQL), Python (pandas, matplotlib), Looker Studio |
| Output | 5 findings, a 2-page dashboard, reproducible SQL and scripts |

**Contents:** [Ask](#1-ask) · [Prepare](#2-prepare) · [Process](#3-process) · [Analyze](#4-analyze) ·
[Share](#5-share--key-findings) · [Act](#6-act) · [Repository layout](#repository-layout) · [Reproduce](#reproduce)

---

## 1. Ask

**Business question:** How much do people who work in software development earn when hired in Brazil,
where are they being hired, and how do the Northeast and Paraíba compare with the Southeast and São Paulo,
from 2020 to the most recent data?

Secondary questions:
- How large is the pay gap between the higher-education code (2124-05) and the technical code (3171-10)?
- How did hiring volume and the net balance (hires minus separations) change year by year?

**Audience:** developers deciding where (or for whom) to work, recruiters, and anyone discussing regional
inequality in the tech job market.

## 2. Prepare

- **Source:** Novo CAGED (Ministry of Labour) microdata, published in BigQuery by Base dos Dados:
  `basedosdados.br_me_caged.microdados_movimentacao`. The table has 297M rows (36 GB) and covers
  **2020-01 to 2026-04** in the version readable with a free account.
- **Occupations:** CBO 2002 codes confirmed in `basedosdados.br_bd_diretorios_brasil.cbo_2002`
  (see [`docs/cbo_dev_occupations.csv`](docs/cbo_dev_occupations.csv)).
  - Core group: **2124-05** Analista de desenvolvimento de sistemas (higher education) and
    **3171-10** Desenvolvedor de sistemas de TI (technical level). Together they account for 91.6% of dev hires.
  - Broader group: 2122-05, 2124-25, 2124-30, 3171-05 and 3171-20. These are in the extract, but the headline numbers do not use them.
- **ROCCC check:** the data is *reliable* (official administrative register), *original* (microdata),
  *comprehensive* for formal (CLT) jobs only, *current* to April 2026, and *cited* (MTE via Base dos Dados).
- **Tools:** BigQuery Sandbox (free tier), Python (`scripts/`) to run SQL with a byte cap, and Looker Studio.

## 3. Process

All rules and their effects are in [`docs/decisions.md`](docs/decisions.md). In short:

- Only the needed columns are selected, and every run is capped at 20 GB (`maximum_bytes_billed`).
  Dry runs validate the SQL. BigQuery gives no byte estimate here because the source table has row-level security.
- `saldo_movimentacao`: 1 = hire, -1 = separation. `indicador_fora_prazo` is 0 for every dev row, so it needs no filter.
- Salary statistics use **hires only**. They exclude intermittent, part-time and apprentice contracts and keep
  salaries between 0.5x and 40x the yearly minimum wage. This keeps 98.4% of the 2020–2025 hires.
- Medians are exact (`PERCENTILE_CONT`) and computed from row-level data, never as a median of monthly medians.
- Values are nominal R$, not adjusted for inflation.

| File | What it does |
|---|---|
| [`sql/00_cbo_dictionary.sql`](sql/00_cbo_dictionary.sql) | Confirms the official CBO titles |
| [`sql/01_profile_table.sql`](sql/01_profile_table.sql) | Rows per month and the latest month |
| [`sql/02_profile_dev_subset.sql`](sql/02_profile_dev_subset.sql) | Indicator values and salary percentiles for the dev subset |
| [`sql/03_extract_monthly_uf.sql`](sql/03_extract_monthly_uf.sql) | Extract: hires, separations and net balance by month, UF and CBO |
| [`sql/04_salary_annual.sql`](sql/04_salary_annual.sql) | Extract: hiring salary p25/median/p75 by year, place and group |
| [`scripts/findings.py`](scripts/findings.py) | Turns the two extracts into the tables below ([`results/findings_tables.md`](results/findings_tables.md)) |

## 4. Analyze

Core devs (2124-05 + 3171-10). Median hiring salary in nominal R$; 2026 covers January to April.

| Year | Brasil | Southeast | Northeast | SP | PB | PB/SP | NE/SE |
|---|---|---|---|---|---|---|---|
| 2020 | 4,500 | 5,000 | 3,068 | 5,500 | 2,922 | 0.53 | 0.61 |
| 2021 | 5,000 | 5,600 | 3,500 | 6,000 | 3,200 | 0.53 | 0.62 |
| 2022 | 5,500 | 6,000 | 3,500 | 6,500 | 3,503 | 0.54 | 0.58 |
| 2023 | 5,508 | 6,096 | 3,437 | 6,500 | 3,008 | 0.46 | 0.56 |
| 2024 | 6,200 | 6,899 | 3,752 | 7,077 | 4,087 | 0.58 | 0.54 |
| 2025 | 6,500 | 7,000 | 3,655 | 7,500 | 3,562 | 0.47 | 0.52 |
| 2026* | 6,356 | 7,000 | 3,920 | 7,500 | 3,300 | 0.44 | 0.56 |

Hires, separations and net balance, core devs, Brasil:

| Year | Hires | Separations | Net balance |
|---|---|---|---|
| 2020 | 89,238 | 71,399 | 17,839 |
| 2021 | 149,276 | 104,731 | 44,545 |
| 2022 | 128,225 | 100,369 | 27,856 |
| 2023 | 88,481 | 83,567 | 4,914 |
| 2024 | 98,725 | 87,099 | 11,626 |
| 2025 | 104,429 | 95,696 | 8,733 |
| 2026* | 33,240 | 32,753 | 487 |

## 5. Share — key findings

1. **Hiring is concentrated in São Paulo.** SP accounts for **51.4%** of all core dev hires in 2020–2025
   (338,092 of 658,324). The Southeast accounts for 68.1%, the Northeast for 6.8% and Paraíba for 0.48%
   (3,128 hires in six years).
2. **The Northeast pays about half, and the gap grew.** In 2025 the median hiring salary was R$ 7,000 in the
   Southeast and R$ 3,655 in the Northeast (ratio 0.52, down from 0.61 in 2020). In nominal terms the Southeast
   median rose 40% between 2020 and 2025 (5,000 → 7,000), while the Northeast median rose 19% (3,068 → 3,655).
   PB vs SP in 2025 was R$ 3,562 vs R$ 7,500 (0.47). PB has only 318–840 valid hires per year, so its ratio
   moves between 0.46 and 0.58.
3. **The degree-level gap is widening.** Nationally, the median hire for 2124-05 (higher education) earned
   1.59x the median for 3171-10 (technical) in 2020 and **1.85x in 2025** (R$ 7,398 vs R$ 4,000).
   The technical-level median has stayed at R$ 4,000 since 2024.
4. **Boom, then cool-down.** Hires peaked in 2021 (149k, net balance +44.5k). Net balance fell to +4.9k in 2023,
   recovered to +11.6k in 2024 and was +8.7k in 2025. January–April 2026 had a net balance of only **+487**,
   the lowest for that period in the series (2025: +2,532; 2023: +802).
5. **Paraíba lost the most hiring volume.** Comparing 2025 with 2021, hires fell to 0.57x in PB,
   0.66x in the Southeast and 0.73x in the Northeast.

**How to read this:** CAGED counts formal (CLT) jobs only and places each job in the **employer's** state.
Remote developers living in PB but hired by SP companies are counted in SP, and PJ contracts are absent.
The regional gap measures where companies hire and what they pay locally, not what every developer in the region earns.

**Dashboard:** built in Looker Studio (now Data Studio) from the two CSVs in `data/`, in a responsive layout with two pages:
*Salários* (2025 KPI cards, median hiring salary by place and by CBO, year × place heatmap) and *Contratações*
(map, monthly hires and separations, net balance by year, hires by state). Details in [`docs/dashboard-looker-studio.md`](docs/dashboard-looker-studio.md).
**Link:** https://datastudio.google.com/reporting/ae381d09-905f-4c60-a5a4-c2bb4f675045 (may ask you to sign in to Google; the [case study](https://www.marcogalvao.com.br/en/projects/mercado-dev-brasil) shows the main charts without it)

## 6. Act

- **For developers in the Northeast:** the local CLT market is small and pays about half of SP.
  The data supports looking at remote roles with Southeast or foreign employers, which CAGED attributes to the employer's state.
- **For companies hiring remotely:** the Northeast has a talent pool that local employers pay about half of SP rates.
  That is a hiring opportunity, and fair-pay policies should account for it.
- **For the analysis itself (next steps):** adjust salaries for inflation (IPCA), add PJ and remote-work sources,
  break hires down by sector (CNAE), sex and age, and refresh with months after April 2026 when they become available.

## Repository layout

```
sql/        BigQuery queries: dictionary, profiling and the two extracts
scripts/    run_query.py (byte-capped runner), findings.py (tables), charts.py (README charts)
data/       the two CSV extracts the dashboard and scripts read
results/    profiling outputs and findings_tables.md
docs/       decisions, dashboard notes, BigQuery setup, case summary, charts (img/)
```

## Reproduce

```powershell
python -m venv .venv
.\.venv\Scripts\python -m pip install -r requirements.txt
$env:GCP_PROJECT = "your-sandbox-project-id"
.\.venv\Scripts\python scripts/run_query.py sql/03_extract_monthly_uf.sql --out data/dev_mov_mensal_uf.csv
.\.venv\Scripts\python scripts/run_query.py sql/04_salary_annual.sql --out data/dev_salario_anual.csv
.\.venv\Scripts\python scripts/findings.py
.\.venv\Scripts\python scripts/charts.py
```

Sandbox setup: [`docs/setup-bigquery-sandbox.md`](docs/setup-bigquery-sandbox.md) (Portuguese).

---
Author: Marco Galvão. Data: Novo CAGED / MTE via [Base dos Dados](https://basedosdados.org). Queries run on 2026-12-07.
