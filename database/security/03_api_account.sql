-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run as bruno_admin in c_28968_bruno_parking_db after the objects compile.
-- Creates the least-privilege account used by the innovation app. The password is
-- read at run time and is not stored in this file. Safe to run again: existing
-- role and user are kept, and grants and synonyms are refreshed.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
ACCEPT api_password CHAR PROMPT 'Password for park_api: ' HIDE

BEGIN
  EXECUTE IMMEDIATE 'CREATE ROLE park_api_role';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE <> -1921 THEN RAISE; END IF;
END;
/

BEGIN
  EXECUTE IMMEDIATE 'CREATE USER park_api IDENTIFIED BY "&&api_password" '
    || 'DEFAULT TABLESPACE park_data TEMPORARY TABLESPACE park_temp';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE <> -1920 THEN RAISE; END IF;
END;
/
UNDEFINE api_password

GRANT CREATE SESSION TO park_api_role;
GRANT park_api_role TO park_api;

GRANT EXECUTE ON pkg_parking TO park_api_role;
GRANT EXECUTE ON prc_add_lot TO park_api_role;
GRANT EXECUTE ON fn_restriction_reason TO park_api_role;
GRANT EXECUTE ON fn_available_spaces TO park_api_role;

GRANT SELECT ON vw_daily_revenue TO park_api_role;
GRANT SELECT ON vw_parking_activity TO park_api_role;
GRANT SELECT ON vw_active_sessions TO park_api_role;
GRANT SELECT ON vw_lot_status TO park_api_role;
GRANT SELECT ON vw_gate_sessions TO park_api_role;
GRANT SELECT ON vw_session_history TO park_api_role;
GRANT SELECT ON vw_alert_list TO park_api_role;
GRANT SELECT ON vw_attendant_list TO park_api_role;
GRANT SELECT ON vw_audit_list TO park_api_role;
GRANT SELECT ON vw_vehicle_types TO park_api_role;

-- Private synonyms so the app can use unqualified names. No table privileges.
BEGIN
  FOR r IN (SELECT column_value AS n FROM TABLE(sys.odcivarchar2list(
              'PKG_PARKING', 'PRC_ADD_LOT', 'FN_RESTRICTION_REASON', 'FN_AVAILABLE_SPACES',
              'VW_DAILY_REVENUE', 'VW_PARKING_ACTIVITY', 'VW_ACTIVE_SESSIONS',
              'VW_LOT_STATUS', 'VW_GATE_SESSIONS', 'VW_SESSION_HISTORY',
              'VW_ALERT_LIST', 'VW_ATTENDANT_LIST', 'VW_VEHICLE_TYPES', 'VW_AUDIT_LIST'))) LOOP
    EXECUTE IMMEDIATE 'CREATE OR REPLACE SYNONYM park_api.' || r.n
      || ' FOR ' || SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') || '.' || r.n;
  END LOOP;
END;
/

SELECT username, account_status FROM dba_users WHERE username = 'PARK_API';
SELECT COUNT(*) AS table_privileges_for_park_api
FROM dba_tab_privs
WHERE grantee IN ('PARK_API', 'PARK_API_ROLE')
  AND privilege IN ('INSERT', 'UPDATE', 'DELETE')
  AND table_name NOT LIKE 'VW\_%' ESCAPE '\';
