-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Set IDs to fixtures in the student's own PDB; this script does not commit.
SET SERVEROUTPUT ON
-- The test creates its own fixtures (rate, lot, attendant) and rolls everything back.
VARIABLE test_lot_id NUMBER
VARIABLE test_attendant_id NUMBER
VARIABLE test_plate VARCHAR2(20)
VARIABLE test_vehicle_type VARCHAR2(30)
EXEC :test_plate := 'TEST-28968'
EXEC :test_vehicle_type := 'CAR'

DECLARE
  l_session_id parking_sessions.session_id%TYPE;
  l_payment_id payments.payment_id%TYPE;
  l_count PLS_INTEGER;
BEGIN
  SAVEPOINT business_test_start;
  SELECT COUNT(*) INTO l_count FROM rates
  WHERE vehicle_type = :test_vehicle_type AND active_flag = 'Y';
  IF l_count = 0 THEN
    INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap, active_flag)
    VALUES (:test_vehicle_type, 500, 0, 3000, 'Y');
  END IF;
  INSERT INTO parking_lots (lot_name, location, capacity)
  VALUES ('Business Test Lot', 'Test fixture', 5)
  RETURNING lot_id INTO :test_lot_id;
  INSERT INTO attendants (full_name) VALUES ('Business Test Attendant')
  RETURNING attendant_id INTO :test_attendant_id;
  pkg_parking.prc_register_entry(
    :test_plate, :test_vehicle_type, :test_lot_id, :test_attendant_id, l_session_id
  );
  DBMS_OUTPUT.PUT_LINE('Created session ' || l_session_id);

  SELECT COUNT(*) INTO l_count
  FROM parking_sessions
  WHERE session_id = l_session_id AND status = 'ACTIVE';
  DBMS_OUTPUT.PUT_LINE(CASE WHEN l_count = 1 THEN 'PASS active session' ELSE 'FAIL active session' END);

  pkg_parking.prc_register_exit(l_session_id, 'CASH', l_payment_id);
  SELECT COUNT(*) INTO l_count
  FROM payments
  WHERE payment_id = l_payment_id AND session_id = l_session_id;
  DBMS_OUTPUT.PUT_LINE(CASE WHEN l_count = 1 THEN 'PASS payment recorded' ELSE 'FAIL payment recorded' END);

  ROLLBACK TO business_test_start;
  DBMS_OUTPUT.PUT_LINE('Business test transaction rolled back.');
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO business_test_start;
    DBMS_OUTPUT.PUT_LINE('Test stopped with expected/actual error: ' || SQLERRM);
    RAISE;
END;
/

