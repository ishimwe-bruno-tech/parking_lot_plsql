-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE FUNCTION fn_available_spaces (
  p_lot_id IN parking_lots.lot_id%TYPE
) RETURN NUMBER
IS
  l_available NUMBER;
BEGIN
  IF p_lot_id IS NULL THEN
    RAISE_APPLICATION_ERROR(-20020, 'A parking-lot ID is required.');
  END IF;

  SELECT capacity - occupied_spaces
    INTO l_available
    FROM parking_lots
   WHERE lot_id = p_lot_id;

  RETURN l_available;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20021, 'Parking lot ' || p_lot_id || ' was not found.');
END fn_available_spaces;
/

