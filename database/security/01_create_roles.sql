-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run as the schema owner in c_28968_bruno_parking_db; provision users separately.
CREATE ROLE parking_clerk_role;
CREATE ROLE parking_manager_role;

GRANT CREATE SESSION TO parking_clerk_role;
GRANT CREATE SESSION TO parking_manager_role;
GRANT EXECUTE ON pkg_parking TO parking_clerk_role;
GRANT SELECT ON vw_active_sessions TO parking_clerk_role;
GRANT SELECT ON vw_parking_activity TO parking_clerk_role;
GRANT SELECT ON vw_daily_revenue TO parking_manager_role;
GRANT SELECT ON vw_parking_activity TO parking_manager_role;
GRANT SELECT ON vw_active_sessions TO parking_manager_role;
GRANT SELECT ON audit_log TO parking_manager_role;
GRANT SELECT ON holidays TO parking_manager_role;

-- Do not grant direct INSERT/UPDATE/DELETE on operational tables to application users.

