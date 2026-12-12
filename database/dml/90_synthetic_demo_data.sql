-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- SYNTHETIC DEMONSTRATION DATA. This is not the City of Austin dataset and must never
-- be presented as source data. Marking: plates start with SYN-, lot and attendant names
-- start with SYNTHETIC, attendant phones start with +000-SYN. The three tariffs are
-- demonstration values. Remove everything with database/dml/91_remove_synthetic_demo_data.sql.
--
-- Run as bruno_admin in c_28968_bruno_parking_db, from the repository root.
-- Sessions are written only through pkg_parking, so capacity, fee and audit rules apply.
-- All sessions are stamped with the current time; no timestamps are edited. The calendar
-- policy still applies: on a weekday or a listed holiday this script stops with ORA-20001
-- and must not be retried or worked around. Run it on a Saturday or Sunday.
SET ECHO ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

DECLARE
  TYPE t_num_tab IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
  TYPE t_str_tab IS TABLE OF VARCHAR2(40);
  l_exists   PLS_INTEGER;
  l_lot_a    parking_lots.lot_id%TYPE;
  l_lot_b    parking_lots.lot_id%TYPE;
  l_lot_c    parking_lots.lot_id%TYPE;
  l_att      t_num_tab;
  l_att_id   attendants.attendant_id%TYPE;
  l_session  parking_sessions.session_id%TYPE;
  l_payment  payments.payment_id%TYPE;
  l_alerts   PLS_INTEGER;
  l_types    t_str_tab := t_str_tab('CAR', 'CAR', 'MOTORCYCLE', 'TRUCK');
  l_methods  t_str_tab := t_str_tab('CASH', 'MOMO');
  -- Plan: lot A takes 12 vehicles and keeps 2 active (40 percent full),
  -- lot B takes 5 and keeps all 3 spaces active (100 percent, near-capacity alert),
  -- lot C takes 10 and keeps none active.
  l_plate_no PLS_INTEGER := 0;

  PROCEDURE add_lot(p_name IN VARCHAR2, p_location IN VARCHAR2, p_capacity IN NUMBER, p_id OUT NUMBER) IS
  BEGIN
    SELECT COUNT(*) INTO l_exists FROM parking_lots WHERE lot_name = p_name;
    IF l_exists > 0 THEN
      RAISE_APPLICATION_ERROR(-20060, 'Synthetic data already present: lot ' || p_name || ' exists. Run the removal script first.');
    END IF;
    prc_add_lot(p_name, p_location, p_capacity, p_id);
  END add_lot;

  PROCEDURE visit(p_lot IN NUMBER, p_idx IN PLS_INTEGER, p_leave IN BOOLEAN) IS
    l_type VARCHAR2(30);
  BEGIN
    l_plate_no := l_plate_no + 1;
    l_type := l_types(MOD(l_plate_no - 1, l_types.COUNT) + 1);
    pkg_parking.prc_register_entry(
      'SYN-' || TO_CHAR(1000 + l_plate_no), l_type, p_lot,
      l_att(MOD(l_plate_no - 1, 3) + 1), l_session);
    IF p_leave THEN
      pkg_parking.prc_register_exit(l_session, l_methods(MOD(l_plate_no, 2) + 1), l_payment);
    END IF;
  END visit;
BEGIN
  SELECT COUNT(*) INTO l_exists FROM vehicles WHERE plate_number LIKE 'SYN-%';
  IF l_exists > 0 THEN
    RAISE_APPLICATION_ERROR(-20060, 'Synthetic data already present. Run the removal script first.');
  END IF;

  -- Demonstration tariffs (only types not configured yet).
  INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap, active_flag)
  SELECT 'CAR', 500, 0, 5000, 'Y' FROM dual WHERE NOT EXISTS (SELECT 1 FROM rates WHERE vehicle_type = 'CAR');
  INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap, active_flag)
  SELECT 'MOTORCYCLE', 200, 0, 2000, 'Y' FROM dual WHERE NOT EXISTS (SELECT 1 FROM rates WHERE vehicle_type = 'MOTORCYCLE');
  INSERT INTO rates (vehicle_type, rate_per_hour, free_minutes, daily_cap, active_flag)
  SELECT 'TRUCK', 1000, 0, 10000, 'Y' FROM dual WHERE NOT EXISTS (SELECT 1 FROM rates WHERE vehicle_type = 'TRUCK');

  FOR i IN 1 .. 3 LOOP
    INSERT INTO attendants (full_name, phone, active_flag)
    VALUES ('SYNTHETIC Attendant ' || i, '+000-SYN-000' || i, 'Y')
    RETURNING attendant_id INTO l_att_id;
    l_att(i) := l_att_id;
  END LOOP;

  add_lot('SYNTHETIC Lot A', 'Synthetic demo, north gate', 5, l_lot_a);
  add_lot('SYNTHETIC Lot B', 'Synthetic demo, near-capacity case', 3, l_lot_b);
  add_lot('SYNTHETIC Lot C', 'Synthetic demo, large lot', 10, l_lot_c);

  -- Lot A: 12 visits, the last 2 stay.
  FOR i IN 1 .. 10 LOOP visit(l_lot_a, i, TRUE); END LOOP;
  FOR i IN 11 .. 12 LOOP visit(l_lot_a, i, FALSE); END LOOP;
  -- Lot B: 2 leave, then 3 stay (full).
  FOR i IN 1 .. 2 LOOP visit(l_lot_b, i, TRUE); END LOOP;
  FOR i IN 3 .. 5 LOOP visit(l_lot_b, i, FALSE); END LOOP;
  -- Lot C: 10 visits, all leave.
  FOR i IN 1 .. 10 LOOP visit(l_lot_c, i, TRUE); END LOOP;

  COMMIT;

  pkg_parking.prc_occupancy_alerts(l_alerts);
  COMMIT;
  DBMS_OUTPUT.PUT_LINE('Synthetic data loaded. Vehicles: ' || l_plate_no || '. Alerts created: ' || l_alerts);
END;
/

SELECT 'SYNTHETIC' AS marker, (SELECT COUNT(*) FROM vehicles WHERE plate_number LIKE 'SYN-%') AS vehicles,
       (SELECT COUNT(*) FROM parking_sessions ps JOIN vehicles v ON v.vehicle_id = ps.vehicle_id WHERE v.plate_number LIKE 'SYN-%') AS sessions,
       (SELECT COUNT(*) FROM parking_sessions ps JOIN vehicles v ON v.vehicle_id = ps.vehicle_id WHERE v.plate_number LIKE 'SYN-%' AND ps.status = 'ACTIVE') AS active_sessions
  FROM dual;
