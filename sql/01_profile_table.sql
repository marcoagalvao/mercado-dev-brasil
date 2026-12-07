-- 01_profile_table.sql
-- Goal: know the table before querying it (Prepare step).
-- Table size and schema come from scripts/table_info.py (metadata API, free):
--   microdados_movimentacao: ~297M rows, ~36 GB, range-partitioned by ano,
--   clustered by mes and sigla_uf. (The __TABLES__ view is not readable on
--   the public basedosdados project, so the API is used instead.)
--
-- Rows per year/month and the most recent month available.
-- Only ano and mes are read, so this costs very little (check with --dry-run).
SELECT ano, mes, COUNT(*) AS movimentacoes
FROM `basedosdados.br_me_caged.microdados_movimentacao`
GROUP BY ano, mes
ORDER BY ano DESC, mes DESC
