#!/usr/bin/env python3
"""Run a SQL query via queryrunner_client and write the results to a CSV file."""

import argparse
import csv
import sys

from queryrunner_client import Client


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--query-file", required=True, help="Path to a file containing the SQL query")
    parser.add_argument("--output", required=True, help="Path to write the resulting CSV file")
    parser.add_argument("--user-email", required=True, help="Uber email to authenticate with queryrunner")
    parser.add_argument("--datasource", default="presto", help="Queryrunner datasource (default: presto)")
    parser.add_argument("--timeout", type=int, default=1800, help="Query timeout in seconds")
    return parser.parse_args()


def main():
    args = parse_args()

    with open(args.query_file, "r") as f:
        sql = f.read()

    qr = Client(user_email=args.user_email, interactive=False)
    cursor = qr.execute(args.datasource, sql, timeout=args.timeout)

    if cursor.is_error:
        error_type = cursor.metadata.get("error_type") or "unknown_error"
        error_message = (cursor.metadata.get("error_message") or "").strip().splitlines()
        first_line = error_message[0] if error_message else "no error message returned"
        raise RuntimeError(f"[{error_type}] {first_line}")

    rows = list(cursor)

    with open(args.output, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=cursor.columns, quoting=csv.QUOTE_ALL, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)

    print(f"Wrote {len(rows)} rows to {args.output}")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"queryrunner failed: {exc}", file=sys.stderr)
        sys.exit(1)
