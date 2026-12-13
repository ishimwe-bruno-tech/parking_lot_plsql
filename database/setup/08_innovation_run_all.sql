-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run from the repository root as bruno_admin in c_28968_bruno_parking_db,
-- after 07_compile_objects.sql. Prompts once for the park_api password.
SET ECHO ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

@plsql\functions\06_fn_restriction_reason.sql
@plsql\procedures\05_prc_add_lot.sql
@database\ddl\05_api_views.sql
@database\security\03_api_account.sql

SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('FN_RESTRICTION_REASON', 'PRC_ADD_LOT', 'VW_LOT_STATUS',
                      'VW_GATE_SESSIONS', 'VW_SESSION_HISTORY', 'VW_ALERT_LIST',
                      'VW_ATTENDANT_LIST', 'VW_VEHICLE_TYPES', 'VW_AUDIT_LIST')
ORDER BY object_type, object_name;

SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, sequence;
