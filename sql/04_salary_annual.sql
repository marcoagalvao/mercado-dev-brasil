-- 04_salary_annual.sql
-- Goal: hiring salary (salário de admissão) per year, geography and occupation group.
-- Exact percentiles (PERCENTILE_CONT) over the cleaned hires defined in 03.
-- Geography levels: Brasil, each region, each UF.
-- Occupation groups: each CBO, 'core' (212405 + 317110) and 'dev_amplo' (all 7).
-- 2026 covers January-April only (latest month in the table).
-- Output: data/dev_salario_anual.csv

WITH salario_minimo AS (
  SELECT * FROM UNNEST([
    STRUCT(2020 AS ano, 1045.0 AS sm), (2021, 1100.0), (2022, 1212.0), (2023, 1320.0),
    (2024, 1412.0), (2025, 1518.0), (2026, 1621.0)])
),
hires AS (
  SELECT
    m.ano, m.sigla_uf, m.cbo_2002, m.salario_mensal AS salario,
    CASE
      WHEN m.sigla_uf IN ('AC','AM','AP','PA','RO','RR','TO') THEN 'Norte'
      WHEN m.sigla_uf IN ('AL','BA','CE','MA','PB','PE','PI','RN','SE') THEN 'Nordeste'
      WHEN m.sigla_uf IN ('DF','GO','MS','MT') THEN 'Centro-Oeste'
      WHEN m.sigla_uf IN ('ES','MG','RJ','SP') THEN 'Sudeste'
      WHEN m.sigla_uf IN ('PR','RS','SC') THEN 'Sul'
    END AS regiao
  FROM `basedosdados.br_me_caged.microdados_movimentacao` AS m
  JOIN salario_minimo AS s USING (ano)
  WHERE m.cbo_2002 IN ('212205','212405','212425','212430','317105','317110','317120')
    AND m.saldo_movimentacao = 1
    AND IFNULL(m.indicador_trabalho_intermitente, '0') != '1'
    AND IFNULL(m.indicador_trabalho_parcial, '0') != '1'
    AND IFNULL(m.indicador_aprendiz, '0') != '1'
    AND m.salario_mensal BETWEEN 0.5 * s.sm AND 40 * s.sm
),
expanded AS (  -- one copy of each hire per occupation group and per geography level
  SELECT h.ano, h.salario, grupo, nivel, local
  FROM hires AS h,
    UNNEST(ARRAY_CONCAT([h.cbo_2002, 'dev_amplo'],
                        IF(h.cbo_2002 IN ('212405','317110'), ['core'], []))) AS grupo,
    UNNEST([STRUCT('Brasil' AS nivel, 'Brasil' AS local),
            STRUCT('Regiao', h.regiao),
            STRUCT('UF', h.sigla_uf)])
)
SELECT DISTINCT
  ano, nivel, local, grupo,
  COUNT(*) OVER w AS admissoes_salario_valido,
  ROUND(PERCENTILE_CONT(salario, 0.25) OVER w, 2) AS salario_p25,
  ROUND(PERCENTILE_CONT(salario, 0.50) OVER w, 2) AS salario_mediano,
  ROUND(PERCENTILE_CONT(salario, 0.75) OVER w, 2) AS salario_p75
FROM expanded
WINDOW w AS (PARTITION BY ano, nivel, local, grupo)
ORDER BY ano, nivel, local, grupo
