-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run after tables, constraints and indexes have been created.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE OR REPLACE VIEW vw_parking_activity AS
SELECT ps.session_id, pl.lot_name, v.plate_number, v.vehicle_type,
       ps.entry_time, ps.exit_time, ps.fee, ps.status,
       a.full_name AS entry_attendant
FROM parking_sessions ps
JOIN parking_lots pl ON pl.lot_id = ps.lot_id
JOIN vehicles v ON v.vehicle_id = ps.vehicle_id
LEFT JOIN attendants a ON a.attendant_id = ps.attendant_id;

CREATE OR REPLACE VIEW vw_daily_revenue AS
SELECT TRUNC(pay.pay_date) AS revenue_day, pl.lot_id, pl.lot_name,
       SUM(pay.amount) AS total_revenue, COUNT(*) AS payment_count
FROM payments pay
JOIN parking_sessions ps ON ps.session_id = pay.session_id
JOIN parking_lots pl ON pl.lot_id = ps.lot_id
GROUP BY TRUNC(pay.pay_date), pl.lot_id, pl.lot_name;

CREATE OR REPLACE VIEW vw_active_sessions AS
SELECT ps.session_id, ps.lot_id, pl.lot_name, v.plate_number,
       ps.entry_time, ps.attendant_id
FROM parking_sessions ps
JOIN parking_lots pl ON pl.lot_id = ps.lot_id
JOIN vehicles v ON v.vehicle_id = ps.vehicle_id
WHERE ps.status = 'ACTIVE'
WITH READ ONLY;

SELECT * FROM vw_parking_activity FETCH FIRST 20 ROWS ONLY;
SELECT * FROM vw_daily_revenue ORDER BY revenue_day DESC FETCH FIRST 20 ROWS ONLY;
SELECT * FROM vw_active_sessions FETCH FIRST 20 ROWS ONLY;

