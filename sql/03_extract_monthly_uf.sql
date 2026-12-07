-- 03_extract_monthly_uf.sql
-- Goal: the small, portable extract used by the dashboard (data/dev_mov_mensal_uf.csv).
-- One row per year x month x UF x occupation with hires, separations, net balance
-- and the count of hires that have a valid salary (see cleaning rules below).
-- Medians are NOT computed here (a median of monthly medians is wrong);
-- they come from 04_salary_annual.sql.
--
-- Cleaning rules (documented in docs/decisions.md):
--   * saldo_movimentacao: 1 = hire (admissão), -1 = separation (desligamento).
--   * indicador_fora_prazo is 0 for every dev row in this table, so late
--     declarations are not present; nothing to filter.
--   * A hire salary is "valid" for salary stats when:
--       - not intermittent, not part-time, not apprentice (indicator = 1 excluded;
--         9 = not informed is kept),
--       - salario_mensal between 0.5x and 40x the federal minimum wage of the year.

WITH dev AS (
  SELECT cbo FROM UNNEST(['212205','212405','212425','212430','317105','317110','317120']) AS cbo
),
salario_minimo AS (  -- federal minimum wage in force for most of each year (R$)
  SELECT * FROM UNNEST([
    STRUCT(2020 AS ano, 1045.0 AS sm), (2021, 1100.0), (2022, 1212.0), (2023, 1320.0),
    (2024, 1412.0), (2025, 1518.0), (2026, 1621.0)])
),
base AS (
  SELECT
    m.ano, m.mes, m.sigla_uf, m.cbo_2002, m.saldo_movimentacao,
    (m.saldo_movimentacao = 1
      AND IFNULL(m.indicador_trabalho_intermitente, '0') != '1'
      AND IFNULL(m.indicador_trabalho_parcial, '0') != '1'
      AND IFNULL(m.indicador_aprendiz, '0') != '1'
      AND m.salario_mensal BETWEEN 0.5 * s.sm AND 40 * s.sm) AS salario_valido
  FROM `basedosdados.br_me_caged.microdados_movimentacao` AS m
  JOIN salario_minimo AS s USING (ano)
  WHERE m.cbo_2002 IN (SELECT cbo FROM dev)
)
SELECT
  ano, mes, sigla_uf,
  CASE
    WHEN sigla_uf IN ('AC','AM','AP','PA','RO','RR','TO') THEN 'Norte'
    WHEN sigla_uf IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
    WHEN sigla_uf IN ('DF','GO','MS','MT') THEN 'Centro-Oeste'
    WHEN sigla_uf IN ('ES','MG','RJ','SP') THEN 'Sudeste'
    WHEN sigla_uf IN ('PR','RS','SC') THEN 'Sul'
  END AS regiao,
  cbo_2002,
  COUNTIF(saldo_movimentacao = 1) AS admissoes,
  COUNTIF(saldo_movimentacao = -1) AS desligamentos,
  SUM(saldo_movimentacao) AS saldo,
  COUNTIF(salario_valido) AS admissoes_salario_valido
FROM base
GROUP BY ano, mes, sigla_uf, regiao, cbo_2002
ORDER BY ano, mes, sigla_uf, cbo_2002
