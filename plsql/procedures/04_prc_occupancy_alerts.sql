-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE PROCEDURE prc_occupancy_alerts (
  p_alerts_created OUT PLS_INTEGER
)
IS
BEGIN
  pkg_parking.prc_occupancy_alerts(p_alerts_created);
END prc_occupancy_alerts;
/

