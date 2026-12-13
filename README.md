# Parking Lot Entry, Fee and Occupancy System

## Project identity

- **Student:** Ishimwe NZAYIZERA Bruno
- **Student ID:** 28968
- **Group:** C
- **Course:** INSY 8311 - Database Development with PL/SQL
- **Instructor:** Eric Maniraguha
- **PDB name:** `c_28968_bruno_parking_db`
- **GitHub repository:** <https://github.com/ishimwe-bruno-tech/parking_lot_plsql>

## Problem and objectives

Many parking facilities still record vehicle movements and calculate fees manually. This makes fee errors, revenue leakage, over-capacity admissions and incomplete change histories more likely.

The project models parking lots, vehicles, tariff rates, attendants, parking sessions, payments, manager alerts and audit events in Oracle. Its objectives are to record entry and exit times, calculate fees consistently, enforce lot capacity, report revenue and occupancy, and preserve an audit trail.

## Data source

The source dataset is the City of Austin **Parking Lot Entrances and Exits** dataset: <https://data.austintexas.gov/d/ij6a-fwpi>. Its details (format, licence, record count, file size, collection date and quality counts) are recorded in [dataset_card.md](data/dataset_card.md), and the dataset file used by the project is `data/raw/dataset.csv`.

For demonstrations and tests the project also includes clearly marked synthetic data: [database/dml/90_synthetic_demo_data.sql](database/dml/90_synthetic_demo_data.sql) and [data/raw/dataset.csv](data/raw/dataset.csv). `data/raw/dataset.csv` is synthetic: every row has `synthetic = Y`, plates start with `SYN-` and lot and attendant names start with `SYNTHETIC`. It is not the City of Austin file. A synthetic parking dataset is also published on Kaggle: <https://www.kaggle.com/datasets/ishimwebruno/parking-lot> (CSV, 600 rows, MIT licence).

## Phase I - Business Process Modeling

The selected process is admitting a vehicle, recording its parking session, and completing the session and payment at exit. The explanation is in [business_process_explanation.md](docs/business_process/business_process_explanation.md). The BPMN diagrams are [entry](docs/business_process/bpmn_entry.svg) and [exit and alerts](docs/business_process/bpmn_exit_alerts.svg), also included in the [business model PDF](docs/Business_Model.pdf).

## Database design

The relational design covers parking lots, vehicle types and rates, vehicles, attendants, parking sessions, payments, alerts, holidays and audit log events. See [normalization.md](docs/design/normalization.md), [data_dictionary.md](docs/design/data_dictionary.md) and the [ERD](docs/design/erd.svg).

## How to run

Use an Oracle installation you are authorized to administer. Review the Oracle data-file locations in the setup scripts before running them. Run every script from the repository root.

1. As a CDB administrator, run `database/setup/01_create_pdb.sql`.
2. Connect to `c_28968_bruno_parking_db` and run `database/setup/02_create_user.sql`, then `03_tablespaces.sql`.
3. Check archive logging with `04_archive_log.sql`, then run `05_verify.sql`.
4. In the PDB, run the DDL in order: `database/ddl/01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql`, `04_views.sql`.
5. Run `database/tests/08_constraint_tests.sql` and `09_cascade_tests.sql`.
6. Run `database/setup/07_compile_objects.sql` and check `USER_OBJECTS` and `USER_ERRORS`.
7. Run `database/security/01_create_roles.sql` and `02_audit_privilege_failures.sql`.
8. Run `database/setup/08_innovation_run_all.sql` for the API views, `prc_add_lot` and the `park_api` account (it prompts for the password).
9. Run `innovation/01_create_job.sql` to create the scheduler job.
10. Run the scripts in `tests/`, then `database/tests/10_validation.sql`.
11. Optional demonstration data: `database/dml/90_synthetic_demo_data.sql` (remove with `91_remove_synthetic_demo_data.sql`).

Scripts use prompts and placeholders. Passwords, wallet files and connection strings are never committed. The web app is described in [innovation/parking-app/RUNNING.md](innovation/parking-app/RUNNING.md).

## PL/SQL, triggers and security

`PKG_PARKING` centralizes entry and exit handling, fee calculation, capacity checks, occupancy alerts and revenue reports. Table constraints enforce key, value and relationship rules. Triggers maintain occupied-space counts and audit DML attempts. The calendar policy denies changes on weekdays and on dates listed in `HOLIDAYS` (ORA-20001) and records each denial in `AUDIT_LOG`. Roles and grants restrict access, and bind variables prevent injection. See [plsql/README.md](plsql/README.md).

## Innovation

Smart automation with `DBMS_SCHEDULER`: the job `JOB_PARKING_OCCUPANCY_ALERTS` runs hourly and calls `PKG_PARKING.PRC_OCCUPANCY_ALERTS`, which stores manager alerts for near-full lots and long-running sessions. A Next.js web app (`innovation/parking-app`) gives gate staff and managers a dashboard, gate screen, session history, lot management and alert list. It connects as the least-privilege account `park_api`. See [innovation/README.md](innovation/README.md).

## Data pipeline and future work

The [pipeline diagram](docs/pipeline/data_pipeline.png) shows the flow: Austin source data, quality profile and 3NF design, Oracle PDB and tables, text staging and validated transformations, PL/SQL business logic, capacity and security rules with audit, and scheduled alerts and reports.

Future work: load and profile the official dataset, plate recognition and online payment integrations, and support for multiple cities.

## Presentation and reports

The final presentation is in [docs/presentation](docs/presentation). The Phase VI answers are in [phase6_report_draft.md](docs/phase6_report_draft.md) and the research log is [research_log.md](docs/research/research_log.md).