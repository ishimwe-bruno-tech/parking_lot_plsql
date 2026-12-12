-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run the first query as a parking_clerk_role user; it should fail with insufficient privilege.
INSERT INTO parking_lots (lot_name, location, capacity)
VALUES ('Unauthorized Test Lot', 'Test Location', 1);

-- Run this block as an authorized test user. The malicious-looking plate is passed as a
-- procedure parameter and never concatenated into executable SQL.
SET SERVEROUTPUT ON
DECLARE
  l_session_id parking_sessions.session_id%TYPE;
BEGIN
  pkg_parking.prc_register_entry(
    ''' OR 1=1 --', 'CAR', 1, NULL, l_session_id
  );
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Injection payload rejected as data: ' || SQLERRM);
END;
/

