# Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
# Project: Parking Lot Entry, Fee and Occupancy System
"""Inspect an unchanged CSV and generate SQL to stage each record as text JSON."""

import argparse
import csv
import hashlib
import json
from collections import Counter
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_SOURCE = PROJECT_ROOT / "data" / "raw" / "austin_parking.csv"
DEFAULT_SQL = PROJECT_ROOT / "database" / "dml" / "05_staging_load.generated.sql"
DEFAULT_REPORT = PROJECT_ROOT / "data" / "dataset_quality_report.json"
STUDENT_HEADER = (
    "-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C\n"
    "-- Project: Parking Lot Entry, Fee and Occupancy System\n"
)


def sql_clob_expression(payload: str) -> str:
    escaped = payload.replace("'", "''")
    chunks = [escaped[index : index + 1500] for index in range(0, len(escaped), 1500)]
    return " || ".join("TO_CLOB('" + chunk + "')" for chunk in chunks) or "EMPTY_CLOB()"


def inspect_csv(source: Path):
    with source.open("r", encoding="utf-8-sig", newline="") as csv_file:
        reader = csv.reader(csv_file)
        try:
            headers = next(reader)
        except StopIteration as exc:
            raise ValueError("The source CSV is empty and has no header row.") from exc

        if not headers or any(not name.strip() for name in headers):
            raise ValueError("Every source CSV column must have a non-empty header.")
        if len(set(headers)) != len(headers):
            raise ValueError("Duplicate CSV headers must be resolved in the mapping before staging.")

        total_rows = 0
        malformed_rows = 0
        exact_rows = Counter()
        missing_by_column = Counter()
        sql_rows = []
        for row in reader:
            total_rows += 1
            if len(row) != len(headers):
                malformed_rows += 1
            values = row[: len(headers)] + [""] * max(0, len(headers) - len(row))
            for name, value in zip(headers, values):
                if not value.strip():
                    missing_by_column[name] += 1
            exact_rows[tuple(row)] += 1
            payload = json.dumps(
                {"fields": headers, "values": row},
                ensure_ascii=True,
                separators=(",", ":"),
            )
            sql_rows.append(
                "INSERT INTO stg_austin_raw (source_row_number, raw_record) "
                "VALUES ('{}', {});".format(total_rows, sql_clob_expression(payload))
            )

    duplicates = sum(count - 1 for count in exact_rows.values() if count > 1)
    digest_hasher = hashlib.sha256()
    with source.open("rb") as source_stream:
        for chunk in iter(lambda: source_stream.read(1024 * 1024), b""):
            digest_hasher.update(chunk)
    digest = digest_hasher.hexdigest()
    report = {
        "source_file": source.name,
        "sha256": digest,
        "file_size_bytes": source.stat().st_size,
        "data_rows": total_rows,
        "headers": headers,
        "malformed_row_width_count": malformed_rows,
        "duplicate_row_count": duplicates,
        "missing_values_by_column": {
            name: missing_by_column.get(name, 0) for name in headers
        },
        "note": "Dates, numeric values and source-specific validity require a verified field mapping.",
    }
    return report, sql_rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    parser.add_argument("--sql-output", type=Path, default=DEFAULT_SQL)
    parser.add_argument("--report-output", type=Path, default=DEFAULT_REPORT)
    args = parser.parse_args()

    source = args.source.resolve()
    if not source.is_file():
        parser.error("Raw CSV not found: {}. Download it unchanged into data/raw/.".format(source))

    report, sql_rows = inspect_csv(source)
    args.sql_output.parent.mkdir(parents=True, exist_ok=True)
    args.report_output.parent.mkdir(parents=True, exist_ok=True)

    generated_sql = [
        STUDENT_HEADER,
        "-- Generated from the unchanged raw CSV by 05_staging_load.py.\n",
        "SET DEFINE OFF\n",
        "WHENEVER SQLERROR EXIT SQL.SQLCODE\n",
        "DELETE FROM stg_austin_raw;\n",
        *[statement + "\n" for statement in sql_rows],
        "COMMIT;\n",
    ]
    args.report_output.write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    print(json.dumps(report, indent=2, ensure_ascii=False))
    if report["data_rows"] < 500:
        if args.sql_output.is_file():
            args.sql_output.unlink()
        parser.error(
            "The source has {} data rows; at least 500 are required. "
            "The quality report was saved to {}.".format(
                report["data_rows"], args.report_output
            )
        )

    args.sql_output.write_text("".join(generated_sql), encoding="utf-8")
    print("Generated staging SQL: {}".format(args.sql_output))


if __name__ == "__main__":
    main()

