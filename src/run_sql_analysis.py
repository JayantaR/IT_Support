"""Execute the Week 1 aggregate SQL file against a local SQLite database."""

from __future__ import annotations

import argparse
import sqlite3
from pathlib import Path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--db", type=Path, default=Path("data/local/tickets.db"))
    parser.add_argument("--sql", type=Path, default=Path("sql/week1_analysis.sql"))
    args = parser.parse_args()
    if not args.db.is_file():
        raise FileNotFoundError(f"Local SQLite database not found: {args.db}")
    script = "\n".join(
        line for line in args.sql.read_text(encoding="utf-8").splitlines()
        if not line.lstrip().startswith("--")
    )

    with sqlite3.connect(args.db) as conn:
        pending = ""
        for line in script.splitlines(keepends=True):
            pending += line
            if sqlite3.complete_statement(pending):
                statement = pending.strip()
                pending = ""
                if not statement:
                    continue
                cursor = conn.execute(statement)
                if cursor.description:
                    headers = [column[0] for column in cursor.description]
                    print("\n" + " | ".join(headers))
                    for row in cursor:
                        print(" | ".join("" if value is None else str(value) for value in row))
        if pending.strip():
            raise ValueError("SQL file ends with an incomplete statement")
        conn.commit()


if __name__ == "__main__":
    main()
