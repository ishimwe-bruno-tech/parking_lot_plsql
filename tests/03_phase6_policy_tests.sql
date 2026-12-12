-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run weekday DML attempts on a weekday and weekend DML on a weekend.
SET SERVEROUTPUT ON
SET PAGESIZE 100
VARIABLE test_lot_id NUMBER
-- Use an unreferenced test lot from the test PDB.
EXEC :test_lot_id := 1

DECLARE
BEGIN
  SAVEPOINT phase6_policy_test;
  DBMS_OUTPUT.PUT_LINE('Database date: ' || TO_CHAR(TRUNC(SYSDATE), 'YYYY-MM-DD DY'));
  DBMS_OUTPUT.PUT_LINE('Restricted date: ' || fn_is_restricted_day(TRUNC(SYSDATE)));

  BEGIN
    INSERT INTO parking_lots (lot_name, location, capacity)
    VALUES ('PHASE6 TEST ' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF3'), 'Test Location', 2);
    DBMS_OUTPUT.PUT_LINE('INSERT outcome: allowed by the calendar policy.');
  EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('INSERT outcome: ' || SQLERRM);
  END;

  BEGIN
    UPDATE parking_lots SET lot_name = lot_name || '_TEST' WHERE lot_id = :test_lot_id;
  EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('UPDATE outcome: ' || SQLERRM);
  END;

  BEGIN
    DELETE FROM parking_lots WHERE lot_id = :test_lot_id;
  EXCEPTION
    WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('DELETE outcome: ' || SQLERRM);
  END;
  ROLLBACK TO phase6_policy_test;
END;
/

SELECT changed_by, changed_at, table_name, operation, result, details
FROM audit_log
WHERE table_name = 'PARKING_LOTS'
ORDER BY changed_at DESC
FETCH FIRST 20 ROWS ONLY;

-- Holiday trigger behavior must be tested on a date present in HOLIDAYS; date-function
-- rollover checks are also available in 01_function_tests.sql.

