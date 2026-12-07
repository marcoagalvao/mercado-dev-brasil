"""Run a SQL file against BigQuery (Sandbox-friendly).

Usage (from the repo root, with the venv active):
    python scripts/run_query.py sql/01_profile_table.sql --dry-run
    python scripts/run_query.py sql/01_profile_table.sql --out results/01_profile_table.csv

- The billing project comes from the GCP_PROJECT environment variable
  (your own Sandbox project ID; queries against basedosdados are billed to it).
- Authentication: the first run opens a browser window where YOU sign in with
  your Google account. The token is cached in your user folder
  (~/.pydata_google_auth), never inside this repository.
- Every real run is capped with maximum_bytes_billed (default 20 GB) so a
  mistake cannot eat the 1 TB monthly Sandbox quota.
- A file can hold several statements separated by a line containing only
  `-- @@` ; each statement is run and saved as <out>_<n>.csv.
"""
import argparse
import os
import sys
from pathlib import Path

import pydata_google_auth
from google.cloud import bigquery

SCOPES = ["https://www.googleapis.com/auth/bigquery"]


def client() -> bigquery.Client:
    project = os.environ.get("GCP_PROJECT")
    if not project:
        sys.exit("Set GCP_PROJECT to your BigQuery Sandbox project ID first.")
    creds = pydata_google_auth.get_user_credentials(SCOPES, use_local_webserver=True)
    return bigquery.Client(project=project, credentials=creds)


def human(n) -> str:
    n = n or 0
    for unit in ["B", "KB", "MB", "GB", "TB"]:
        if n < 1024:
            return f"{n:.1f} {unit}"
        n /= 1024
    return f"{n:.1f} PB"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("sql_file")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--out", help="CSV output path (single statement) or prefix")
    ap.add_argument("--max-gb", type=float, default=20.0)
    args = ap.parse_args()

    text = Path(args.sql_file).read_text(encoding="utf-8")
    statements = [s.strip() for s in text.split("\n-- @@\n") if s.strip()]
    bq = client()

    for i, sql in enumerate(statements, start=1):
        dry = bq.query(sql, job_config=bigquery.QueryJobConfig(dry_run=True, use_query_cache=False))
        if dry.total_bytes_processed is None:
            # basedosdados applies row-level security to this table, and BigQuery
            # returns no byte estimate for such tables. The maximum_bytes_billed
            # cap below still protects the quota; real usage is printed after the run.
            print(f"[{i}/{len(statements)}] dry run OK (valid SQL); no byte estimate (row-level security on source table)")
        else:
            print(f"[{i}/{len(statements)}] dry run: {human(dry.total_bytes_processed)} would be processed")
        if args.dry_run:
            continue
        cfg = bigquery.QueryJobConfig(maximum_bytes_billed=int(args.max_gb * 1024**3))
        job = bq.query(sql, job_config=cfg)
        df = job.to_dataframe()
        print(f"billed: {human(job.total_bytes_billed)} (processed {human(job.total_bytes_processed)})")
        print(df.head(60).to_string())
        print(f"rows: {len(df)}")
        if args.out:
            out = Path(args.out)
            if len(statements) > 1:
                out = out.with_name(f"{out.stem}_{i}{out.suffix}")
            out.parent.mkdir(parents=True, exist_ok=True)
            df.to_csv(out, index=False, encoding="utf-8")
            print(f"saved {out}")


if __name__ == "__main__":
    main()
