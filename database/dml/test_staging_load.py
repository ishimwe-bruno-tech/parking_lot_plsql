"""Focused tests for the CSV staging helper's record threshold."""

import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).with_name("05_staging_load.py")


class StagingLoadTests(unittest.TestCase):
    def run_staging(self, data_rows):
        temporary_directory = tempfile.TemporaryDirectory()
        self.addCleanup(temporary_directory.cleanup)
        root = Path(temporary_directory.name)
        source = root / "source.csv"
        sql_output = root / "staging.sql"
        report_output = root / "report.json"
        with source.open("w", encoding="utf-8", newline="") as csv_file:
            csv_file.write("lot_name\n")
            for index in range(data_rows):
                csv_file.write("Lot {}\n".format(index))
        sql_output.write_text("stale output", encoding="utf-8")

        result = subprocess.run(
            [
                sys.executable,
                str(SCRIPT),
                "--source",
                str(source),
                "--sql-output",
                str(sql_output),
                "--report-output",
                str(report_output),
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        return result, sql_output, report_output

    def test_rejects_fewer_than_500_rows_but_saves_quality_report(self):
        result, sql_output, report_output = self.run_staging(499)

        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(sql_output.exists())
        self.assertEqual(json.loads(report_output.read_text(encoding="utf-8"))["data_rows"], 499)
        self.assertIn("at least 500 are required", result.stderr)

    def test_generates_staging_sql_at_500_rows(self):
        result, sql_output, report_output = self.run_staging(500)

        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(sql_output.is_file())
        self.assertEqual(json.loads(report_output.read_text(encoding="utf-8"))["data_rows"], 500)


if __name__ == "__main__":
    unittest.main()
