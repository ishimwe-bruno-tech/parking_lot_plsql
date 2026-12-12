-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE PROCEDURE prc_revenue_report (
  p_from_date IN TIMESTAMP,
  p_to_date   IN TIMESTAMP,
  p_report    OUT SYS_REFCURSOR
)
IS
BEGIN
  pkg_parking.prc_revenue_report(p_from_date, p_to_date, p_report);
END prc_revenue_report;
/

