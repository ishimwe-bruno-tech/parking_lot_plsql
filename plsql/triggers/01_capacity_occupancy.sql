-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Locks the lot row before checking capacity to prevent concurrent over-admission.
CREATE OR REPLACE TRIGGER trg_sessions_capacity
BEFORE INSERT OR UPDATE OF lot_id, status ON parking_sessions
FOR EACH ROW
DECLARE
  l_capacity parking_lots.capacity%TYPE;
  l_occupied parking_lots.occupied_spaces%TYPE;

  PROCEDURE add_occupancy(p_lot_id IN parking_lots.lot_id%TYPE) IS
  BEGIN
    SELECT capacity, occupied_spaces
      INTO l_capacity, l_occupied
      FROM parking_lots
     WHERE lot_id = p_lot_id
       FOR UPDATE;

    IF l_occupied >= l_capacity THEN
      pkg_audit.log_attempt(
        'PARKING_SESSIONS',
        'INSERT',
        'DENIED',
        'Capacity check rejected entry for lot ' || p_lot_id || '.'
      );
      RAISE_APPLICATION_ERROR(-20030, 'Parking lot is full; entry was not registered.');
    END IF;

    UPDATE parking_lots
       SET occupied_spaces = occupied_spaces + 1
     WHERE lot_id = p_lot_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20031, 'Parking lot does not exist.');
  END add_occupancy;

  PROCEDURE remove_occupancy(p_lot_id IN parking_lots.lot_id%TYPE) IS
  BEGIN
    UPDATE parking_lots
       SET occupied_spaces = occupied_spaces - 1
     WHERE lot_id = p_lot_id
       AND occupied_spaces > 0;

    IF SQL%ROWCOUNT = 0 THEN
      pkg_audit.log_attempt(
        'PARKING_SESSIONS',
        'UPDATE',
        'DENIED',
        'Occupancy decrement rejected for lot ' || p_lot_id || '.'
      );
      RAISE_APPLICATION_ERROR(-20032, 'Occupancy count is inconsistent; session change was cancelled.');
    END IF;
  END remove_occupancy;
BEGIN
  IF INSERTING THEN
    IF :NEW.status = 'ACTIVE' THEN
      add_occupancy(:NEW.lot_id);
    END IF;
  ELSE
    IF :OLD.status = 'ACTIVE'
       AND (:NEW.status <> 'ACTIVE' OR :NEW.lot_id <> :OLD.lot_id) THEN
      remove_occupancy(:OLD.lot_id);
    END IF;

    IF :NEW.status = 'ACTIVE'
       AND (:OLD.status <> 'ACTIVE' OR :NEW.lot_id <> :OLD.lot_id) THEN
      add_occupancy(:NEW.lot_id);
    END IF;
  END IF;
END trg_sessions_capacity;
/

