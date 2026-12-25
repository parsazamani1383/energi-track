"""Build the EnergiTrack PostgreSQL database and export the ML dataset.

    pip install psycopg2-binary
    python scripts/setup_database.py --password YOUR_PASSWORD
    python scripts/setup_database.py --password YOUR_PASSWORD --reset   # rebuild
"""
import argparse
import getpass
import os
import sys
from pathlib import Path

try:
    import psycopg2
    from psycopg2 import sql
except ImportError:
    sys.exit("psycopg2 is missing. Run: pip install psycopg2-binary")

ROOT = Path(__file__).resolve().parent.parent
SQL_FILES = ["database/schema.sql", "data/sample_data.sql",
             "database/indexes.sql", "database/views.sql"]


def connect(args, dbname):
    return psycopg2.connect(host=args.host, port=args.port, user=args.user,
                            password=args.password, dbname=dbname)


def create_database(args):
    conn = connect(args, "postgres")
    conn.autocommit = True
    with conn.cursor() as cur:
        cur.execute("SELECT 1 FROM pg_database WHERE datname = %s", (args.db,))
        exists = cur.fetchone() is not None
        if exists and not args.reset:
            sys.exit(f"Database '{args.db}' already exists. Use --reset to DELETE and rebuild it.")
        name = sql.Identifier(args.db)
        if exists:
            cur.execute(sql.SQL("DROP DATABASE {}").format(name))
        cur.execute(sql.SQL("CREATE DATABASE {} ENCODING 'UTF8' TEMPLATE template0").format(name))
    conn.close()


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--host", default=os.getenv("PGHOST", "localhost"))
    p.add_argument("--port", default=os.getenv("PGPORT", "5432"))
    p.add_argument("--user", default=os.getenv("PGUSER", "postgres"))
    p.add_argument("--password", default=os.getenv("PGPASSWORD"))
    p.add_argument("--db", default="energitrack")
    p.add_argument("--reset", action="store_true", help="drop the database first")
    p.add_argument("--csv", default=str(ROOT / "ml_dataset.csv"), help="output dataset")
    args = p.parse_args()
    if args.password is None:
        args.password = getpass.getpass(f"Password for PostgreSQL user '{args.user}': ")

    create_database(args)
    conn = connect(args, args.db)
    conn.set_client_encoding("UTF8")
    with conn, conn.cursor() as cur:          # one transaction: all or nothing
        for file in SQL_FILES:
            print(f"Running {file} ...", flush=True)
            cur.execute((ROOT / file).read_text(encoding="utf-8-sig"))

    with conn, conn.cursor() as cur:
        for table in ("production_record", "energy_consumption",
                      "material_consumption", "maintenance", "plant_hour"):
            cur.execute(sql.SQL("SELECT COUNT(*) FROM {}").format(sql.Identifier(table)))
            print(f"  {table:22} {cur.fetchone()[0]:>8} rows")
        with open(args.csv, "w", encoding="utf-8", newline="") as f:
            cur.copy_expert(
                "COPY (SELECT * FROM vw_ml_dataset ORDER BY timestamp, production_unit_code) "
                "TO STDOUT WITH (FORMAT csv, HEADER)", f)
    conn.close()
    print(f"Done. ML dataset: {args.csv}")


if __name__ == "__main__":
    main()
