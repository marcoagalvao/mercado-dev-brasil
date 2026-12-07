-- 00_cbo_dictionary.sql
-- Goal: confirm the official CBO 2002 titles for the software families
-- 2122 (engenheiros em computação), 2124 (analistas de TI) and
-- 3171 (técnicos de desenvolvimento de sistemas e aplicações).
-- Source: Base dos Dados directory table built from the MTE CBO 2002 files.
-- Small dimension table: a few hundred KB per run.

SELECT *
FROM `basedosdados.br_bd_diretorios_brasil.cbo_2002`
WHERE SUBSTR(cbo_2002, 1, 4) IN ('2122', '2124', '3171')
ORDER BY cbo_2002
