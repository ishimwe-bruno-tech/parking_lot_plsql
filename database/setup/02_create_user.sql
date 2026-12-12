-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run connected to c_28968_bruno_parking_db as an authorized PDB administrator.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- bruno_admin is created by 01_create_pdb.sql as the PDB administrator.
GRANT CREATE SESSION TO bruno_admin;
GRANT DBA TO bruno_admin;

SELECT username, account_status, common
FROM dba_users
WHERE username = 'BRUNO_ADMIN';

