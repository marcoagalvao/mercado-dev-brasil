-- 02_profile_dev_subset.sql
-- Goal: understand the dev-occupation subset before cleaning it (Process step).
-- Reads only the columns needed; the cbo filter cannot prune partitions, so
-- check the cost with --dry-run first.
-- Dev occupations (see docs/cbo_dev_occupations.csv): families 2122, 2124 and
-- 3171, restricted to software roles.

-- 1) Categorical values that drive the cleaning rules.
SELECT
  tipo_movimentacao,
  saldo_movimentacao,
  indicador_fora_prazo,
  indicador_trabalho_intermitente,
  indicador_trabalho_parcial,
  indicador_aprendiz,
  COUNT(*) AS n
FROM `basedosdados.br_me_caged.microdados_movimentacao`
WHERE cbo_2002 IN ('212205','212405','212425','212430','317105','317110','317120')
GROUP BY 1,2,3,4,5,6
ORDER BY n DESC
-- @@
-- 2) Salary distribution of admissions, per occupation (all years pooled).
SELECT
  cbo_2002,
  COUNT(*) AS admissoes,
  COUNTIF(salario_mensal IS NULL) AS sal_null,
  COUNTIF(salario_mensal <= 0) AS sal_zero_ou_negativo,
  COUNTIF(salario_mensal > 0 AND salario_mensal < 1000) AS sal_abaixo_1000,
  COUNTIF(salario_mensal > 50000) AS sal_acima_50k,
  APPROX_QUANTILES(IF(salario_mensal > 0, salario_mensal, NULL), 100) AS percentis
FROM `basedosdados.br_me_caged.microdados_movimentacao`
WHERE cbo_2002 IN ('212205','212405','212425','212430','317105','317110','317120')
  AND saldo_movimentacao = 1
GROUP BY cbo_2002
ORDER BY admissoes DESC
