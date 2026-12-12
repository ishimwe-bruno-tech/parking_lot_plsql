-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run in a clean test PDB after constraints and before policy triggers.
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  l_rate_id rates.rate_id%TYPE;
BEGIN
  SAVEPOINT constraint_test_start;
  INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap)
  VALUES ('TEST_CONSTRAINT_CAR', 100, 0, 1000)
  RETURNING rate_id INTO l_rate_id;

  BEGIN
    INSERT INTO rates (rate_id, vehicle_type, rate_per_hour, free_minutes, daily_cap)
    VALUES (l_rate_id, 'TEST_PK_DUP', 100, 0, 1000);
    DBMS_OUTPUT.PUT_LINE('FAIL: duplicate primary key was accepted.');
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN DBMS_OUTPUT.PUT_LINE('PASS PK: ' || SQLERRM);
  END;

  BEGIN
    INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap)
    VALUES ('TEST_CONSTRAINT_CAR', 100, 0, 1000);
    DBMS_OUTPUT.PUT_LINE('FAIL: duplicate unique vehicle type was accepted.');
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN DBMS_OUTPUT.PUT_LINE('PASS UNIQUE: ' || SQLERRM);
  END;

  BEGIN
    INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap)
    VALUES (NULL, 100, 0, 1000);
    DBMS_OUTPUT.PUT_LINE('FAIL: NOT NULL violation was accepted.');
  EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('PASS NOT NULL: ' || SQLERRM);
  END;

  BEGIN
    INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap)
    VALUES ('TEST_BAD_RATE', 0, 0, 1000);
    DBMS_OUTPUT.PUT_LINE('FAIL: CHECK violation was accepted.');
  EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('PASS CHECK: ' || SQLERRM);
  END;

  BEGIN
    INSERT INTO vehicles (plate_number, vehicle_type)
    VALUES ('TEST999', 'NO_SUCH_RATE');
    DBMS_OUTPUT.PUT_LINE('FAIL: orphan foreign key was accepted.');
  EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('PASS FOREIGN KEY: ' || SQLERRM);
  END;

  ROLLBACK TO constraint_test_start;
  DBMS_OUTPUT.PUT_LINE('Fixture rolled back; no test rows retained.');
END;
/

SELECT constraint_name, constraint_type, status, validated
FROM user_constraints
WHERE table_name IN ('PARKING_LOTS', 'RATES', 'VEHICLES', 'ATTENDANTS',
                     'PARKING_SESSIONS', 'PAYMENTS', 'ALERTS', 'HOLIDAYS', 'AUDIT_LOG')
ORDER BY table_name, constraint_type, constraint_name;

