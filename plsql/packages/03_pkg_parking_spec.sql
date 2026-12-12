-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE PACKAGE pkg_parking AS
  PROCEDURE prc_register_entry (
    p_plate_number IN vehicles.plate_number%TYPE,
    p_vehicle_type IN vehicles.vehicle_type%TYPE,
    p_lot_id       IN parking_lots.lot_id%TYPE,
    p_attendant_id IN parking_sessions.attendant_id%TYPE,
    p_session_id   OUT parking_sessions.session_id%TYPE
  );

  PROCEDURE prc_register_exit (
    p_session_id IN parking_sessions.session_id%TYPE,
    p_method     IN payments.method%TYPE,
    p_payment_id OUT payments.payment_id%TYPE
  );

  PROCEDURE prc_revenue_report (
    p_from_date IN TIMESTAMP,
    p_to_date   IN TIMESTAMP,
    p_report    OUT SYS_REFCURSOR
  );

  PROCEDURE prc_occupancy_alerts (
    p_alerts_created OUT PLS_INTEGER,
    p_capacity_threshold IN NUMBER DEFAULT 0.90,
    p_long_stay_hours IN PLS_INTEGER DEFAULT 24
  );
END pkg_parking;
/

