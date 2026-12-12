-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run after 08_constraint_tests.sql and before Phase VI policy triggers.
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  l_rate_id rates.rate_id%TYPE;
  l_vehicle_id vehicles.vehicle_id%TYPE;
  l_lot_id parking_lots.lot_id%TYPE;
  l_attendant_id attendants.attendant_id%TYPE;
  l_session_id parking_sessions.session_id%TYPE;
  l_payment_id payments.payment_id%TYPE;
  l_count PLS_INTEGER;
BEGIN
  SAVEPOINT cascade_test_start;
  INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap)
  VALUES ('TEST_CASCADE_CAR', 100, 0, 1000)
  RETURNING rate_id INTO l_rate_id;

  INSERT INTO vehicles (plate_number, vehicle_type)
  VALUES ('CASCADE-01', 'TEST_CASCADE_CAR')
  RETURNING vehicle_id INTO l_vehicle_id;

  INSERT INTO parking_lots (lot_name, location, capacity)
  VALUES ('Cascade Test Lot', 'Test Location', 5)
  RETURNING lot_id INTO l_lot_id;

  INSERT INTO attendants (full_name, phone)
  VALUES ('Cascade Test Attendant', '000-CASCADE')
  RETURNING attendant_id INTO l_attendant_id;

  INSERT INTO parking_sessions (
    vehicle_id, lot_id, attendant_id, entry_time, exit_time, fee, status
  ) VALUES (
    l_vehicle_id, l_lot_id, l_attendant_id,
    SYSTIMESTAMP - INTERVAL '1' HOUR, SYSTIMESTAMP, 100, 'COMPLETED'
  ) RETURNING session_id INTO l_session_id;

  INSERT INTO payments (session_id, amount, method)
  VALUES (l_session_id, 100, 'CASH')
  RETURNING payment_id INTO l_payment_id;

  DELETE FROM attendants WHERE attendant_id = l_attendant_id;
  SELECT COUNT(*) INTO l_count
  FROM parking_sessions
  WHERE session_id = l_session_id AND attendant_id IS NULL;
  DBMS_OUTPUT.PUT_LINE(CASE WHEN l_count = 1 THEN 'PASS SET NULL' ELSE 'FAIL SET NULL' END);

  BEGIN
    DELETE FROM vehicles WHERE vehicle_id = l_vehicle_id;
    DBMS_OUTPUT.PUT_LINE('FAIL NO ACTION: referenced vehicle deletion succeeded.');
  EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('PASS NO ACTION: ' || SQLERRM);
  END;

  DELETE FROM parking_sessions WHERE session_id = l_session_id;
  SELECT COUNT(*) INTO l_count FROM payments WHERE payment_id = l_payment_id;
  DBMS_OUTPUT.PUT_LINE(CASE WHEN l_count = 0 THEN 'PASS CASCADE' ELSE 'FAIL CASCADE' END);

  ROLLBACK TO cascade_test_start;
  DBMS_OUTPUT.PUT_LINE('All referential-action fixtures rolled back.');
END;
/

