# Parking Lot Entry, Fee and Occupancy System

## Project identity

- **Student:** Ishimwe NZAYIZERA Bruno
- **Student ID:** 28968
- **Group:** C
- **Course:** INSY 8311 – Database Development with PL/SQL
- **Instructor:** Eric Maniraguha
- **PDB name:** `c_28968_bruno_parking_db`
- **GitHub repository:** <https://github.com/ishimwe-bruno-tech/parking_lot_plsql>

## Problem and objectives

Many parking facilities still record vehicle movements and calculate fees manually. This makes fee errors, revenue leakage, over-capacity admissions and incomplete change histories more likely.

The project models parking lots, vehicles, tariff rates, attendants, parking sessions, payments, manager alerts and audit events in Oracle. Its objectives are to record entry and exit times, calculate fees consistently, enforce lot capacity, report revenue and occupancy, and preserve an audit trail.

## Data source

The proposal identifies the City of Austin **Parking Lot Entrances and Exits** dataset: <https://data.austintexas.gov/d/ij6a-fwpi>. The project will use the downloaded source as the unmodified raw file. Dataset licence, format, row count, file size, collection date, field definitions and quality counts must be verified from the downloaded copy before submission; see [dataset_card.md](data/dataset_card.md). The source portal returned HTTP 403 in the current environment, so no dataset file or metadata has been fabricated.

## Phase I – Business Process Modeling

The selected process is admitting a vehicle, recording its parking session, and completing the session and payment at exit. The process explanation is in [business_process_explanation.md](docs/business_process/business_process_explanation.md). Draw and publish the swimlane diagram yourself in draw.io, Lucidchart or Canva, then add the viewable link here and in the explanation:

- **Tool:** draw.io (recommended; confirm the tool you use)
- **Published diagram:** _Add the link after publishing and testing it in a private browser window._

## Database design

The proposed relational design covers parking lots, vehicle types/rates, vehicles, attendants, parking sessions, payments, alerts, holidays and audit log events. See [normalization.md](docs/design/normalization.md), [data_dictionary.md](docs/design/data_dictionary.md) and the [ERD image](docs/design/erd.png) (to be created). Create the crow's-foot ERD yourself and save the editable source and exported image under `docs/design/`; it must match the final Oracle constraints.

## How to run

Use an Oracle installation you are authorized to administer. Review and adapt the Oracle data-file locations and local settings before running setup scripts.

1. As an authorized CDB administrator, run `database/setup/01_create_pdb.sql`.
2. Connect to `c_28968_bruno_parking_db` and run `database/setup/02_create_user.sql`, then `03_tablespaces.sql`.
3. Check archive logging with `04_archive_log.sql`; do not change a shared lab server's CDB setting.
4. Run `05_verify.sql` and save output that includes the actual PDB and connection user.
5. If available, configure EM Express with `database/setup/06_em_express.sql` and capture the port/PDB evidence; otherwise use SQL Developer's DBA panel.
6. In the PDB, run DDL in order: `database/ddl/01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql`, `04_views.sql`.
7. Run `database/tests/08_constraint_tests.sql` and `09_cascade_tests.sql` before installing calendar triggers; load verified data as described in [database/dml/README.md](database/dml/README.md). Generate staging SQL with `python database\dml\05_staging_load.py`, then run `05_staging_load.sql`. The helper requires at least 500 source rows and saves its quality report even when the file is below that minimum. Cleaning and operational loading deliberately stop until the real source fields and mappings are reviewed.
8. Run `database/setup/07_compile_objects.sql`; check `USER_ERRORS` and object statuses.
9. Run `database/tests/10_validation.sql` and scripts in `tests/` after source mapping, fixtures and the relevant triggers are ready. Record expected and actual output; do not present unrun scripts as test evidence.
10. Configure the `DBMS_SCHEDULER` job as described in [innovation/README.md](innovation/README.md), using a least-privilege Oracle account and a verified PDB connection.

Setup scripts use prompts/placeholders. Do not commit passwords, wallet files, connection strings or other secrets.

## PL/SQL, triggers and security

The planned package centralizes entry/exit handling, fee calculation, capacity checks, occupancy alerts and revenue reports. Table constraints enforce key, value and relationship rules. Triggers maintain occupied-space counts and audit DML attempts. Phase VI requires a weekday/public-holiday restriction; because this is in tension with operating a parking gate on weekdays, review the documented policy and instructor interpretation before enabling it in a live operational database. Database grants and bind variables are used to restrict access and avoid injection.

## Innovation

The proposal selects **smart automation** with `DBMS_SCHEDULER`: a periodic PL/SQL job checks near-full lots and long-running sessions and stores manager alerts. See [innovation/README.md](innovation/README.md). Live execution and screenshots must be captured in the student's Oracle PDB.

## Data pipeline, challenges and future work

The planned pipeline is: Austin raw parking events → verified quality profile and 3NF design → Oracle PDB/tables → text staging and validated transformations → PL/SQL business logic → capacity/security rules and audit → scheduled alerts and reports. Create the required [pipeline diagram](docs/pipeline/data_pipeline.png) after the source mapping and actual deployment are verified.

**Current challenge:** the source portal blocked access from the development environment (HTTP 403), so the raw file, licence, row counts and data-quality metrics are not yet verified. The project keeps those facts unclaimed rather than substituting invented values.

**Future work:** after the core database is verified, add a live user-facing dashboard, integrations for plate recognition and online payments, and support for multiple cities. These remain outside the current proposal's scope.

## Phase VI evidence and Phase VII presentation

Keep actual screenshots, PDB verification, SQL Trace/TKPROF output, test results and the final presentation in their required folders. This workspace has not been connected to the student's PDB; those results must be generated and checked in that environment. Presentation slides and submitted work must be reviewed and defended by the student.

The Phase VI answers are drafted in [phase6_report_draft.md](docs/phase6_report_draft.md); add actual screenshots, TKPROF measurements and personal feedback before exporting the required PDF. The Phase 0 research log is [research_log.md](docs/research/research_log.md).

## References

Use only sources you personally verify and read. The research log and final APA references must be completed from those sources; do not treat unverified entries as citations.

