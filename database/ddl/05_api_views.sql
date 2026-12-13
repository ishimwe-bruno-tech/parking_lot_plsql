-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Read-only views for the innovation app. Run after the tables and functions exist.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE VIEW vw_lot_status AS
SELECT lot_id, lot_name, location, capacity, occupied_spaces,
       capacity - occupied_spaces AS free_spaces
FROM parking_lots
WITH READ ONLY;

-- Active sessions with the fee that would be charged if the vehicle left now.
-- The quote is NULL when the vehicle type has no active tariff.
CREATE OR REPLACE VIEW vw_gate_sessions AS
SELECT ps.session_id, v.plate_number, v.vehicle_type, ps.lot_id, pl.lot_name,
       ps.entry_time, a.full_name AS attendant_name,
       CASE WHEN r.active_flag = 'Y'
            THEN fn_calc_fee(ps.entry_time, SYSTIMESTAMP, v.vehicle_type)
       END AS quoted_fee
FROM parking_sessions ps
JOIN vehicles v ON v.vehicle_id = ps.vehicle_id
JOIN parking_lots pl ON pl.lot_id = ps.lot_id
JOIN rates r ON r.vehicle_type = v.vehicle_type
LEFT JOIN attendants a ON a.attendant_id = ps.attendant_id
WHERE ps.status = 'ACTIVE'
WITH READ ONLY;

CREATE OR REPLACE VIEW vw_session_history AS
SELECT ps.session_id, v.plate_number, v.vehicle_type, pl.lot_name,
       ps.entry_time, ps.exit_time, ps.fee, ps.status
FROM parking_sessions ps
JOIN vehicles v ON v.vehicle_id = ps.vehicle_id
JOIN parking_lots pl ON pl.lot_id = ps.lot_id
ORDER BY ps.entry_time DESC
FETCH FIRST 200 ROWS ONLY
WITH READ ONLY;

CREATE OR REPLACE VIEW vw_alert_list AS
SELECT al.alert_id, al.lot_id, pl.lot_name, al.message, al.created_at
FROM alerts al
LEFT JOIN parking_lots pl ON pl.lot_id = al.lot_id
WITH READ ONLY;

CREATE OR REPLACE VIEW vw_audit_list AS
SELECT log_id, table_name, operation, changed_by, changed_at, result, details
FROM audit_log
WITH READ ONLY;

CREATE OR REPLACE VIEW vw_attendant_list AS
SELECT attendant_id, full_name
FROM attendants
WHERE active_flag = 'Y'
WITH READ ONLY;

CREATE OR REPLACE VIEW vw_vehicle_types AS
SELECT vehicle_type, rate_per_hour, free_minutes, daily_cap
FROM rates
WHERE active_flag = 'Y'
WITH READ ONLY;

SELECT view_name FROM user_views
WHERE view_name IN ('VW_LOT_STATUS', 'VW_GATE_SESSIONS', 'VW_SESSION_HISTORY',
                    'VW_ALERT_LIST', 'VW_ATTENDANT_LIST', 'VW_VEHICLE_TYPES', 'VW_AUDIT_LIST')
ORDER BY view_name;
