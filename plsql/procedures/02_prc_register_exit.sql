-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE PROCEDURE prc_register_exit (
  p_session_id IN parking_sessions.session_id%TYPE,
  p_method     IN payments.method%TYPE,
  p_payment_id OUT payments.payment_id%TYPE
)
IS
BEGIN
  pkg_parking.prc_register_exit(p_session_id, p_method, p_payment_id);
END prc_register_exit;
/

