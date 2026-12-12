-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
SET PAGESIZE 100
SET LINESIZE 180

SELECT DATE '2026-12-11' AS check_date, fn_is_restricted_day(DATE '2026-12-11') AS expected_weekday
FROM dual;
SELECT DATE '2026-12-12' AS check_date, fn_is_restricted_day(DATE '2026-12-12') AS expected_weekend
FROM dual;

-- Tests that the upcoming-month range handles December-to-January rollover.
SELECT DATE '2027-01-01' AS holiday_test_date,
       fn_is_upcoming_month_holiday(DATE '2027-01-01', DATE '2026-12-15') AS configured_holiday
FROM dual;

SELECT lot_id, fn_available_spaces(lot_id) AS available_spaces
FROM parking_lots
ORDER BY lot_id;

-- Compare fee outputs with the verified business rule and active tariffs.
SELECT vehicle_type,
       fn_calc_fee(TIMESTAMP '2026-12-01 08:00:00',
                   TIMESTAMP '2026-12-01 08:30:00',
                   vehicle_type) AS fee_for_30_minutes
FROM rates
WHERE active_flag = 'Y'
FETCH FIRST 10 ROWS ONLY;

