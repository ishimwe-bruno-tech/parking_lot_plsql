# Loading and cleaning

## Source data

1. Store the official download unchanged under `data/raw/`; record file size, download date and SHA-256 digest in `data/dataset_card.md`.
2. Record the source schema and quality counts in the dataset card.
3. `STG_AUSTIN_RAW` retains every source column as text. Generate the staging SQL with `python database/dml/05_staging_load.py`, then run `05_staging_load.sql`. The helper requires at least 500 data rows; below that it saves the quality report and leaves no staging SQL.
4. `06_clean.sql` applies conversions and `07_load_tables.sql` loads parent tables before child tables. Document every conversion, rejected row and count.
5. Run `database/tests/10_validation.sql`.

Focused tests for the staging helper: `python -m unittest database.dml.test_staging_load` from the project root.

## Synthetic demonstration data (not source data)

`90_synthetic_demo_data.sql` creates marked demonstration rows (plates `SYN-`, lots and attendants named `SYNTHETIC`, three demonstration tariffs) through `pkg_parking`, so the app and reports can be shown. It is not the City of Austin dataset. It runs on a Saturday or Sunday; on a weekday the calendar policy denies it. `91_remove_synthetic_demo_data.sql` removes it.