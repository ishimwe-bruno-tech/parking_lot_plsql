# Source-specific load instructions

The Austin portal returned HTTP 403 in the implementation environment. Do not run source-specific transformations until you have obtained the official CSV and verified the dataset's licence, headers, fields, row count and delimiter.

1. Save the official download unchanged under `data/raw/`; compute and record file size, download date and SHA-256 digest.
2. Record the source schema and quality counts in `data/dataset_card.md`.
3. Update `STG_AUSTIN_RAW` and the load scripts to retain every source column as text. Use SQL Developer Import Data, SQL*Loader or an external table.
4. Keep raw source measures separate from synthetic fixtures used to test operational features such as payments or attendants.
5. Document every conversion, normalization, rejected row and count. Load parent tables before child tables.
6. Run `database/tests/10_validation.sql` and retain the actual output.

The current raw-record landing table is a placeholder for source inspection, not proof that the dataset has been loaded.

The staging helper requires at least 500 data rows. Below that threshold it saves the quality report but does not leave staging SQL behind. Run its focused tests with `python -m unittest database.dml.test_staging_load` from the project root.

