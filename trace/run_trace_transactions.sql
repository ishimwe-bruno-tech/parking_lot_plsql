-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run in c_28968_bruno_parking_db with privileges to enable session SQL Trace.
SET ECHO ON
SET TIMING ON
SET PAGESIZE 100

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'PARKING_REVENUE';
BEGIN
  DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
END;
/
SELECT * FROM vw_daily_revenue
WHERE revenue_day >= TRUNC(SYSDATE) - 30
ORDER BY revenue_day, lot_id;
BEGIN
  DBMS_SESSION.SESSION_TRACE_DISABLE;
END;
/

ALTER SESSION SET TRACEFILE_IDENTIFIER = 'PARKING_OCCUPANCY';
BEGIN
  DBMS_SESSION.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
END;
/
SELECT pl.lot_id, pl.lot_name, pl.capacity, pl.occupied_spaces,
       fn_available_spaces(pl.lot_id) AS available_spaces
FROM parking_lots pl
ORDER BY pl.lot_name;
BEGIN
  DBMS_SESSION.SESSION_TRACE_DISABLE;
END;
/

