# Parking occupancy smart automation

## Purpose

The Phase 0 proposal selects smart automation. A `DBMS_SCHEDULER` job periodically invokes `PKG_PARKING.PRC_OCCUPANCY_ALERTS`. The procedure creates an alert for a lot at or above the configured occupancy threshold and for an active session exceeding the configured age threshold.

## Database and security

The job must run in the student's own PDB, not a shared or unrelated database. Configure a dedicated owner or authorized schema with only the required object privileges. The job calls PL/SQL; the database tables, constraints and triggers remain authoritative. Do not embed credentials in source files or commit wallet/configuration secrets.

## Configure and run

1. Connect to `c_28968_bruno_parking_db` as the schema owner after the package and tables compile.
2. Verify `PKG_PARKING.PRC_OCCUPANCY_ALERTS` manually and inspect the created `ALERTS` rows.
3. Configure the schedule in `innovation/01_create_job.sql` after reviewing the run interval and job owner.
4. Verify status, last run and next run in `USER_SCHEDULER_JOBS` and `USER_SCHEDULER_JOB_RUN_DETAILS`.
5. Capture screenshots showing the student's PDB name, the job status and resulting alerts. Store real output under `innovation/screenshots/`.

The live database and screenshots are not available in the implementation environment; do not claim the job ran until verified on the student's PDB.

