"""Print size, partitioning and schema of BigQuery tables (metadata only, no query cost).

Usage: python scripts/table_info.py basedosdados.br_me_caged.microdados_movimentacao [...]
"""
import sys

from run_query import client

bq = client()
for ref in sys.argv[1:]:
    t = bq.get_table(ref)
    print(f"== {ref}")
    print(f"rows={t.num_rows:,} size_gb={t.num_bytes / 1024**3:.2f} modified={t.modified}")
    print(f"partitioning: time={t.time_partitioning} range={t.range_partitioning} clustering={t.clustering_fields}")
    for f in t.schema:
        print(f"  {f.name}: {f.field_type}")
