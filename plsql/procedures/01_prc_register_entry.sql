-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE PROCEDURE prc_register_entry (
  p_plate_number IN vehicles.plate_number%TYPE,
  p_vehicle_type IN vehicles.vehicle_type%TYPE,
  p_lot_id       IN parking_lots.lot_id%TYPE,
  p_attendant_id IN parking_sessions.attendant_id%TYPE,
  p_session_id   OUT parking_sessions.session_id%TYPE
)
IS
BEGIN
  pkg_parking.prc_register_entry(
    p_plate_number, p_vehicle_type, p_lot_id, p_attendant_id, p_session_id
  );
END prc_register_entry;
/

