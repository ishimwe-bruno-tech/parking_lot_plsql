# Parking occupancy smart automation

## Purpose

A `DBMS_SCHEDULER` job periodically invokes `PKG_PARKING.PRC_OCCUPANCY_ALERTS`. The procedure creates an alert for a lot at or above the occupancy threshold (90 percent by default) and for an active session older than the long-stay limit (24 hours by default).

## Database and security

The job runs in the PDB `c_28968_bruno_parking_db`. It calls PL/SQL, and the tables, constraints and triggers remain authoritative. No credentials are stored in source files.

## Configure and run

1. Connect to the PDB as the schema owner after the package and tables compile.
2. Run `PKG_PARKING.PRC_OCCUPANCY_ALERTS` manually and inspect the `ALERTS` rows.
3. Run `innovation/01_create_job.sql`. The job `JOB_PARKING_OCCUPANCY_ALERTS` runs hourly (`FREQ=HOURLY;INTERVAL=1`) and commits its own alert batch.
4. Check status, last run and next run in `USER_SCHEDULER_JOBS` and `USER_SCHEDULER_JOB_RUN_DETAILS`.

## Web app

`innovation/parking-app` is a Next.js app with a dashboard, gate screen, session history, lot management and alert list. Every write calls a PL/SQL procedure; reads use granted views. See [parking-app/RUNNING.md](parking-app/RUNNING.md).