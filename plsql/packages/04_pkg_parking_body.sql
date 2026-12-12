-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE PACKAGE BODY pkg_parking AS
  FUNCTION normalize_plate(p_plate IN vehicles.plate_number%TYPE)
    RETURN vehicles.plate_number%TYPE
  IS
  BEGIN
    RETURN UPPER(TRIM(p_plate));
  END normalize_plate;

  PROCEDURE prc_register_entry (
    p_plate_number IN vehicles.plate_number%TYPE,
    p_vehicle_type IN vehicles.vehicle_type%TYPE,
    p_lot_id       IN parking_lots.lot_id%TYPE,
    p_attendant_id IN parking_sessions.attendant_id%TYPE,
    p_session_id   OUT parking_sessions.session_id%TYPE
  )
  IS
    l_vehicle_id vehicles.vehicle_id%TYPE;
    l_existing_type vehicles.vehicle_type%TYPE;
    l_plate vehicles.plate_number%TYPE;
    l_requested_type vehicles.vehicle_type%TYPE;
    l_active_rate_count PLS_INTEGER;
  BEGIN
    SAVEPOINT entry_start;
    l_plate := normalize_plate(p_plate_number);
    l_requested_type := UPPER(TRIM(p_vehicle_type));

    IF l_plate IS NULL OR l_requested_type IS NULL OR p_lot_id IS NULL THEN
      RAISE_APPLICATION_ERROR(-20040, 'Plate number, vehicle type and parking-lot ID are required.');
    END IF;
    IF NOT REGEXP_LIKE(l_plate, '^[A-Z0-9-]{2,20}$') THEN
      RAISE_APPLICATION_ERROR(-20049, 'Plate number may contain only 2-20 letters, digits or hyphens.');
    END IF;

    SELECT COUNT(*)
      INTO l_active_rate_count
      FROM rates
     WHERE vehicle_type = l_requested_type
       AND active_flag = 'Y';
    IF l_active_rate_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20048, 'No active tariff is configured for vehicle type ' || l_requested_type || '.');
    END IF;

    BEGIN
      SELECT vehicle_id, vehicle_type
        INTO l_vehicle_id, l_existing_type
        FROM vehicles
       WHERE UPPER(TRIM(plate_number)) = l_plate;

      IF l_existing_type <> l_requested_type THEN
        RAISE_APPLICATION_ERROR(-20047, 'The supplied vehicle type does not match the registered plate.');
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          INSERT INTO vehicles (plate_number, vehicle_type)
          VALUES (l_plate, l_requested_type)
          RETURNING vehicle_id INTO l_vehicle_id;
        EXCEPTION
          WHEN DUP_VAL_ON_INDEX THEN
            SELECT vehicle_id, vehicle_type
              INTO l_vehicle_id, l_existing_type
              FROM vehicles
             WHERE UPPER(TRIM(plate_number)) = l_plate;
            IF l_existing_type <> l_requested_type THEN
              RAISE_APPLICATION_ERROR(-20047, 'The supplied vehicle type does not match the registered plate.');
            END IF;
        END;
    END;

    INSERT INTO parking_sessions (vehicle_id, lot_id, attendant_id, entry_time, status)
    VALUES (l_vehicle_id, p_lot_id, p_attendant_id, SYSTIMESTAMP, 'ACTIVE')
    RETURNING session_id INTO p_session_id;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO entry_start;
      RAISE;
  END prc_register_entry;

  PROCEDURE prc_register_exit (
    p_session_id IN parking_sessions.session_id%TYPE,
    p_method     IN payments.method%TYPE,
    p_payment_id OUT payments.payment_id%TYPE
  )
  IS
    l_entry_time parking_sessions.entry_time%TYPE;
    l_exit_time parking_sessions.exit_time%TYPE := SYSTIMESTAMP;
    l_status parking_sessions.status%TYPE;
    l_vehicle_type vehicles.vehicle_type%TYPE;
    l_fee parking_sessions.fee%TYPE;
  BEGIN
    SAVEPOINT exit_start;

    IF p_session_id IS NULL THEN
      RAISE_APPLICATION_ERROR(-20041, 'A parking-session ID is required.');
    END IF;

    SELECT ps.entry_time, ps.status, v.vehicle_type
      INTO l_entry_time, l_status, l_vehicle_type
      FROM parking_sessions ps
      JOIN vehicles v ON v.vehicle_id = ps.vehicle_id
     WHERE ps.session_id = p_session_id
       FOR UPDATE OF ps.status;

    IF l_status <> 'ACTIVE' THEN
      RAISE_APPLICATION_ERROR(-20042, 'The parking session is not active or has already been closed.');
    END IF;

    IF p_method IS NULL OR UPPER(TRIM(p_method)) NOT IN ('CASH', 'MOMO') THEN
      RAISE_APPLICATION_ERROR(-20043, 'Payment method must be CASH or MOMO.');
    END IF;

    l_fee := fn_calc_fee(l_entry_time, l_exit_time, l_vehicle_type);

    UPDATE parking_sessions
       SET exit_time = l_exit_time,
           fee = l_fee,
           status = 'COMPLETED'
     WHERE session_id = p_session_id;

    INSERT INTO payments (session_id, amount, method)
    VALUES (p_session_id, l_fee, UPPER(TRIM(p_method)))
    RETURNING payment_id INTO p_payment_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      ROLLBACK TO exit_start;
      RAISE_APPLICATION_ERROR(-20044, 'Parking session ' || p_session_id || ' was not found.');
    WHEN OTHERS THEN
      ROLLBACK TO exit_start;
      RAISE;
  END prc_register_exit;

  PROCEDURE prc_revenue_report (
    p_from_date IN TIMESTAMP,
    p_to_date   IN TIMESTAMP,
    p_report    OUT SYS_REFCURSOR
  )
  IS
  BEGIN
    IF p_from_date IS NULL OR p_to_date IS NULL OR p_to_date <= p_from_date THEN
      RAISE_APPLICATION_ERROR(-20045, 'Provide a valid report range with end after start.');
    END IF;

    OPEN p_report FOR
      SELECT pl.lot_id, pl.lot_name, v.vehicle_type,
             SUM(pay.amount) AS total_revenue, COUNT(*) AS payment_count
        FROM payments pay
        JOIN parking_sessions ps ON ps.session_id = pay.session_id
        JOIN parking_lots pl ON pl.lot_id = ps.lot_id
        JOIN vehicles v ON v.vehicle_id = ps.vehicle_id
       WHERE pay.pay_date >= p_from_date
         AND pay.pay_date < p_to_date
       GROUP BY pl.lot_id, pl.lot_name, v.vehicle_type
       ORDER BY pl.lot_name, v.vehicle_type;
  END prc_revenue_report;

  PROCEDURE prc_occupancy_alerts (
    p_alerts_created OUT PLS_INTEGER,
    p_capacity_threshold IN NUMBER DEFAULT 0.90,
    p_long_stay_hours IN PLS_INTEGER DEFAULT 24
  )
  IS
    CURSOR c_alerts IS
      SELECT pl.lot_id, 'Near capacity: lot=' || TO_CHAR(pl.lot_id)
             || ' (' || pl.lot_name || ') is at least '
             || TO_CHAR(p_capacity_threshold * 100) || '% occupied.' AS message
        FROM parking_lots pl
       WHERE pl.occupied_spaces / pl.capacity >= p_capacity_threshold
         AND NOT EXISTS (
           SELECT 1
             FROM alerts a
            WHERE a.lot_id = pl.lot_id
              AND a.message LIKE 'Near capacity: lot=' || TO_CHAR(pl.lot_id) || ' (%'
              AND a.created_at >= CAST(TRUNC(SYSTIMESTAMP) AS TIMESTAMP)
         )
      UNION ALL
      SELECT ps.lot_id, 'Long stay: session=' || TO_CHAR(ps.session_id)
             || ' has exceeded ' || TO_CHAR(p_long_stay_hours) || ' hours.'
        FROM parking_sessions ps
       WHERE ps.status = 'ACTIVE'
         AND ps.entry_time < SYSTIMESTAMP - NUMTODSINTERVAL(p_long_stay_hours, 'HOUR')
         AND NOT EXISTS (
           SELECT 1
             FROM alerts a
            WHERE a.lot_id = ps.lot_id
              AND a.message LIKE 'Long stay: session=' || TO_CHAR(ps.session_id) || '%'
              AND a.created_at >= CAST(TRUNC(SYSTIMESTAMP) AS TIMESTAMP)
         );

    TYPE t_lot_ids IS TABLE OF alerts.lot_id%TYPE INDEX BY PLS_INTEGER;
    TYPE t_messages IS TABLE OF alerts.message%TYPE INDEX BY PLS_INTEGER;
    l_lot_ids t_lot_ids;
    l_messages t_messages;
  BEGIN
    IF p_capacity_threshold <= 0 OR p_capacity_threshold > 1 OR p_long_stay_hours <= 0 THEN
      RAISE_APPLICATION_ERROR(-20046, 'Alert threshold must be in (0, 1] and long-stay hours must be positive.');
    END IF;

    p_alerts_created := 0;
    OPEN c_alerts;
    LOOP
      FETCH c_alerts BULK COLLECT INTO l_lot_ids, l_messages LIMIT 100;
      EXIT WHEN l_lot_ids.COUNT = 0;

      FORALL i IN 1 .. l_lot_ids.COUNT
        INSERT INTO alerts (lot_id, message) VALUES (l_lot_ids(i), l_messages(i));

      p_alerts_created := p_alerts_created + l_lot_ids.COUNT;
    END LOOP;
    CLOSE c_alerts;
  EXCEPTION
    WHEN OTHERS THEN
      IF c_alerts%ISOPEN THEN
        CLOSE c_alerts;
      END IF;
      RAISE;
  END prc_occupancy_alerts;
END pkg_parking;
/

