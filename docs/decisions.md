# Data decisions and limitations

Every number in the README comes from `sql/` queries run on 2026-12-07 against
`basedosdados.br_me_caged.microdados_movimentacao`. The outputs are saved in `data/` and `results/`.

## Source and coverage

| Item | Value | Evidence |
|---|---|---|
| Table | `basedosdados.br_me_caged.microdados_movimentacao` (Novo CAGED microdata, MTE) | `results/00_table_info.txt` |
| Size | 296,996,863 rows, 36.29 GB; range-partitioned by `ano`, clustered by `mes`, `sigla_uf` | `results/00_table_info.txt` |
| Period available | 2020-01 to **2026-04** | `results/01_rows_per_month.csv` |
| CBO titles | `basedosdados.br_bd_diretorios_brasil.cbo_2002` | `results/00_cbo_dictionary.csv` |

The Base dos Dados page lists coverage up to 2026-10. The table this account can read ends in 2026-04.
The source table has row-level security (`rowLevelSecurityApplied: true` in the job statistics),
so the most recent months are probably reserved for paid (BD Pro) access. This was not confirmed.

## Cost control

- Only the needed columns are selected, and no query uses `SELECT *` on the movements table.
- Dry runs (`--dry-run`) validate the SQL, but because of the row-level security BigQuery **returns no byte
  estimate** for this table. To compensate, every run has `maximum_bytes_billed` = 20 GB
  (`scripts/run_query.py`), and the bytes actually used are printed after each run.
- The runs reported 0 B billed to the Sandbox project.

## Occupations (CBO)

- The core group is `212405` (analista de desenvolvimento de sistemas, higher-education level) and
  `317110` (desenvolvedor de sistemas de TI, technical level).
- The broader group (`dev_amplo`) adds 212205, 212425, 212430, 317105 and 317120. See `docs/cbo_dev_occupations.csv`.
- The official titles were confirmed in the Base dos Dados CBO table. A web mirror (ocupacoes.com.br) still
  shows older titles, such as "programador de sistemas de informação" for 317110.
- Headline findings use the **core** group, which accounts for 691,614 of the 754,942 dev hires in the table (91.6%).

## Cleaning rules

| Rule | Why | Effect |
|---|---|---|
| `saldo_movimentacao = 1` is a hire and `-1` is a separation | Table definition | — |
| `indicador_fora_prazo`: no filter | It is 0 for every dev row, so late declarations are not in this table | Counts may differ slightly from MTE releases, which revise for late declarations |
| Salary statistics use hires only (hiring salary) | Separations carry the last salary and mix tenure effects | — |
| Exclude intermittent, part-time and apprentice contracts (indicator = 1; 9 = not informed is kept) | Their monthly salary is not comparable to full time | — |
| Keep salaries between 0.5x and 40x the federal minimum wage of the year | Removes zeros, typos (for example R$ 0.01) and extreme values | 98.4% of 2020-2025 hires kept |
| Medians computed from row-level data with `PERCENTILE_CONT` | A median of monthly medians would be wrong | — |
| Values are **nominal R$** (not inflation-adjusted) | Keeps the project simple | Real growth is lower than nominal |

Minimum wage values used (R$): 2020 1,045; 2021 1,100; 2022 1,212; 2023 1,320; 2024 1,412; 2025 1,518; 2026 1,621.
**These were typed from memory of the federal decrees and not checked against an official source in this project.**
For 2023, 1,320 is the value from May onwards. A small change to these values only moves the 0.5x floor and the 40x ceiling, which affects very few rows.

## Limitations that change how to read the findings

1. **CAGED covers formal (CLT) jobs only.** PJ contractors, freelancers and people working for foreign
   companies are not counted, and they are a large part of the dev market.
2. **The location is the employer's establishment, not the worker's home.** A developer living in Paraíba
   who works remotely for a São Paulo company is counted in SP. Regional gaps are therefore gaps in
   *where companies hire*, not in where developers live.
3. **Small samples for Paraíba.** Between 125 and 840 valid hires per year, so the PB median moves a lot
   from year to year. Read it as a range, not as a precise point.
4. **2026 is partial** (January to April). It is compared only with January to April of earlier years.
5. CBO codes are declared by employers, and the same job can be filed under different codes.
