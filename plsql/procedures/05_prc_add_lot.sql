-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Creates a parking lot. Does not commit: the caller commits the complete operation.
-- Error codes (range -20050 to -20059):
--   -20050 lot name and location are required
--   -20051 capacity must be a whole number from 1 to 999999
--   -20052 a lot with this name already exists
CREATE OR REPLACE PROCEDURE prc_add_lot (
  p_lot_name IN parking_lots.lot_name%TYPE,
  p_location IN parking_lots.location%TYPE,
  p_capacity IN parking_lots.capacity%TYPE,
  p_lot_id   OUT parking_lots.lot_id%TYPE
)
IS
  l_name     parking_lots.lot_name%TYPE;
  l_location parking_lots.location%TYPE;
  l_count    PLS_INTEGER;
BEGIN
  SAVEPOINT add_lot_start;
  l_name := TRIM(p_lot_name);
  l_location := TRIM(p_location);

  IF l_name IS NULL OR l_location IS NULL THEN
    RAISE_APPLICATION_ERROR(-20050, 'Lot name and location are required.');
  END IF;

  IF p_capacity IS NULL OR p_capacity < 1 OR p_capacity > 999999
     OR p_capacity <> TRUNC(p_capacity) THEN
    RAISE_APPLICATION_ERROR(-20051, 'Capacity must be a whole number from 1 to 999999.');
  END IF;

  SELECT COUNT(*)
    INTO l_count
    FROM parking_lots
   WHERE UPPER(lot_name) = UPPER(l_name);
  IF l_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20052, 'A parking lot named ' || l_name || ' already exists.');
  END IF;

  INSERT INTO parking_lots (lot_name, location, capacity)
  VALUES (l_name, l_location, p_capacity)
  RETURNING lot_id INTO p_lot_id;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO add_lot_start;
    RAISE;
END prc_add_lot;
/
