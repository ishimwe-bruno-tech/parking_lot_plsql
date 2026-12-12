-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run in c_28968_bruno_parking_db if EM Express is available in this Oracle release.
BEGIN
  DBMS_XDB_CONFIG.SETHTTPSPORT(5568);
END;
/

SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS https_port FROM dual;
PROMPT If this Oracle release does not provide EM Express, show the same PDB/user/tablespaces in SQL Developer's DBA panel.

