-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run after source mapping, load and cleanup; retain the actual query output.
SET PAGESIZE 100
SET LINESIZE 220

SELECT 'PARKING_LOTS' AS table_name, COUNT(*) AS row_count FROM parking_lots
UNION ALL SELECT 'RATES', COUNT(*) FROM rates
UNION ALL SELECT 'VEHICLES', COUNT(*) FROM vehicles
UNION ALL SELECT 'ATTENDANTS', COUNT(*) FROM attendants
UNION ALL SELECT 'PARKING_SESSIONS', COUNT(*) FROM parking_sessions
UNION ALL SELECT 'PAYMENTS', COUNT(*) FROM payments
UNION ALL SELECT 'ALERTS', COUNT(*) FROM alerts
UNION ALL SELECT 'HOLIDAYS', COUNT(*) FROM holidays
UNION ALL SELECT 'STG_AUSTIN_RAW', COUNT(*) FROM stg_austin_raw
ORDER BY 1;

SELECT 'VEHICLES_WITHOUT_RATE' AS check_name, COUNT(*) AS issue_count
FROM vehicles v LEFT JOIN rates r ON r.vehicle_type = v.vehicle_type
WHERE r.rate_id IS NULL
UNION ALL
SELECT 'SESSIONS_WITHOUT_VEHICLE', COUNT(*)
FROM parking_sessions ps LEFT JOIN vehicles v ON v.vehicle_id = ps.vehicle_id
WHERE v.vehicle_id IS NULL
UNION ALL
SELECT 'SESSIONS_WITHOUT_LOT', COUNT(*)
FROM parking_sessions ps LEFT JOIN parking_lots pl ON pl.lot_id = ps.lot_id
WHERE pl.lot_id IS NULL
UNION ALL
SELECT 'PAYMENTS_WITHOUT_SESSION', COUNT(*)
FROM payments pay LEFT JOIN parking_sessions ps ON ps.session_id = pay.session_id
WHERE ps.session_id IS NULL;

SELECT constraint_name, table_name, status, validated
FROM user_constraints
WHERE constraint_type IN ('P', 'R', 'U', 'C')
ORDER BY table_name, constraint_name;

-- After staging is mapped, compare source rows to accepted + rejected rows and explain differences.
SELECT COUNT(*) AS staged_rows FROM stg_austin_raw;

