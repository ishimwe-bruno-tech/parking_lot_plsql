-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Removes only the rows created by 90_synthetic_demo_data.sql (marked SYN- / SYNTHETIC).
-- Run as bruno_admin in c_28968_bruno_parking_db. The calendar policy still applies:
-- on a weekday or holiday this stops with ORA-20001; do not retry or work around it.
-- The three demonstration tariffs (CAR, MOTORCYCLE, TRUCK) are removed too, so keep
-- this script out of any database that already uses real tariffs.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DELETE FROM payments
 WHERE session_id IN (SELECT ps.session_id FROM parking_sessions ps
                        JOIN vehicles v ON v.vehicle_id = ps.vehicle_id
                       WHERE v.plate_number LIKE 'SYN-%');
DELETE FROM parking_sessions
 WHERE vehicle_id IN (SELECT vehicle_id FROM vehicles WHERE plate_number LIKE 'SYN-%');
DELETE FROM vehicles WHERE plate_number LIKE 'SYN-%';
DELETE FROM alerts WHERE lot_id IN (SELECT lot_id FROM parking_lots WHERE lot_name LIKE 'SYNTHETIC%');
DELETE FROM parking_lots WHERE lot_name LIKE 'SYNTHETIC%';
DELETE FROM attendants WHERE full_name LIKE 'SYNTHETIC%';
DELETE FROM rates WHERE vehicle_type IN ('CAR', 'MOTORCYCLE', 'TRUCK');
COMMIT;
