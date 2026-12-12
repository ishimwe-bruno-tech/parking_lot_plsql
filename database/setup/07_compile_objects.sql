-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run from the repository root in c_28968_bruno_parking_db after DDL.
SET ECHO ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@plsql\functions\01_fn_is_public_holiday.sql
@plsql\functions\02_fn_is_restricted_day.sql
@plsql\functions\03_fn_calc_fee.sql
@plsql\functions\04_fn_available_spaces.sql
@plsql\functions\05_fn_is_upcoming_month_holiday.sql
@plsql\packages\01_pkg_audit_spec.sql
@plsql\packages\02_pkg_audit_body.sql
@plsql\packages\03_pkg_parking_spec.sql
@plsql\packages\04_pkg_parking_body.sql
@plsql\triggers\01_capacity_occupancy.sql
@plsql\triggers\02_policy_and_audit.sql
@plsql\procedures\01_prc_register_entry.sql
@plsql\procedures\02_prc_register_exit.sql
@plsql\procedures\03_prc_revenue_report.sql
@plsql\procedures\04_prc_occupancy_alerts.sql

SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER')
ORDER BY object_type, object_name;

SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, sequence;

