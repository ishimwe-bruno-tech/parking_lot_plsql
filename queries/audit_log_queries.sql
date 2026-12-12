-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
SET PAGESIZE 100
SET LINESIZE 200

SELECT log_id, changed_by, changed_at, table_name, operation, result, details
FROM audit_log
ORDER BY changed_at DESC
FETCH FIRST 100 ROWS ONLY;

SELECT changed_by, table_name, operation, result, COUNT(*) AS attempt_count
FROM audit_log
WHERE changed_at >= SYSTIMESTAMP - INTERVAL '30' DAY
GROUP BY changed_by, table_name, operation, result
ORDER BY changed_by, table_name, operation, result;

-- Privilege-denied statements may be visible only in Oracle's configured audit trail.
SELECT dbusername, object_name, action_name, return_code, event_timestamp
FROM unified_audit_trail
WHERE return_code <> 0
  AND object_name IN ('PARKING_LOTS', 'VEHICLES', 'PARKING_SESSIONS', 'PAYMENTS')
ORDER BY event_timestamp DESC
FETCH FIRST 100 ROWS ONLY;

