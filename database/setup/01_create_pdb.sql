-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run as SYSDBA in CDB$ROOT on a local/authorized Oracle CDB. Requires OMF.
SET ECHO ON
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

SHOW PARAMETER db_create_file_dest
PROMPT Confirm DB_CREATE_FILE_DEST is configured before creating the PDB.
ACCEPT admin_password CHAR PROMPT 'Enter the lab-only PDB admin password: ' HIDE

CREATE PLUGGABLE DATABASE c_28968_bruno_parking_db
  ADMIN USER bruno_admin IDENTIFIED BY "&&admin_password"
  ROLES = (DBA);

ALTER PLUGGABLE DATABASE c_28968_bruno_parking_db OPEN;
ALTER PLUGGABLE DATABASE c_28968_bruno_parking_db SAVE STATE;

UNDEFINE admin_password
PROMPT PDB created and saved open. Verify before continuing.

