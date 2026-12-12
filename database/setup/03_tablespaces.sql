-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run connected to c_28968_bruno_parking_db as an authorized PDB administrator.
-- Use a directory writable by the Oracle database service, not a client-side path.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
ACCEPT datafile_dir CHAR PROMPT 'Oracle datafile directory (absolute path, no trailing slash): '

CREATE TABLESPACE park_data
  DATAFILE '&&datafile_dir\park_data01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE park_idx
  DATAFILE '&&datafile_dir\park_idx01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE park_temp
  TEMPFILE '&&datafile_dir\park_temp01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER bruno_admin DEFAULT TABLESPACE park_data;
ALTER USER bruno_admin TEMPORARY TABLESPACE park_temp;
ALTER USER bruno_admin QUOTA UNLIMITED ON park_data;
ALTER USER bruno_admin QUOTA UNLIMITED ON park_idx;

UNDEFINE datafile_dir

