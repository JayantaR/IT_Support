"""Load the local source CSV into SQLite in bounded memory."""

from __future__ import annotations

import argparse
import sqlite3
from pathlib import Path

import pandas as pd


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv_path", type=Path, help="Path to the approved local ticket CSV")
    parser.add_argument("--db", type=Path, default=Path("data/local/tickets.db"))
    parser.add_argument("--chunksize", type=int, default=100_000)
    args = parser.parse_args()

    if not args.csv_path.is_file():
        raise FileNotFoundError(args.csv_path)
    args.db.parent.mkdir(parents=True, exist_ok=True)
    if args.db.exists():
        raise FileExistsError(f"Refusing to overwrite existing database: {args.db}")

    with sqlite3.connect(args.db) as conn:
        for index, chunk in enumerate(
            pd.read_csv(args.csv_path, chunksize=args.chunksize, low_memory=False)
        ):
            chunk.to_sql("tickets", conn, if_exists="replace" if index == 0 else "append", index=False)
            print(f"Loaded chunk {index + 1:,} ({len(chunk):,} rows)", flush=True)
        conn.execute("CREATE INDEX IF NOT EXISTS ix_tickets_created_at ON tickets(created_at)")
        conn.execute("CREATE INDEX IF NOT EXISTS ix_tickets_priority ON tickets(priority)")
        conn.commit()
    print(f"Created local database: {args.db} (keep it untracked)")


if __name__ == "__main__":
    main()
