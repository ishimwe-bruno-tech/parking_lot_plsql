-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run as SYSDBA for the PDB/archive checks and as bruno_admin for user/tablespace checks.
SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 100
WHENEVER SQLERROR EXIT SQL.SQLCODE

SHOW CON_NAME
SELECT name, open_mode, restricted
FROM v$pdbs
WHERE name = 'C_28968_BRUNO_PARKING_DB';

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'BRUNO_ADMIN';

SELECT tablespace_name, username, max_bytes
FROM dba_ts_quotas
WHERE username = 'BRUNO_ADMIN'
  AND tablespace_name IN ('PARK_DATA', 'PARK_IDX')
ORDER BY tablespace_name;

SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('PARK_DATA', 'PARK_IDX', 'PARK_TEMP')
ORDER BY tablespace_name;

SELECT tablespace_name, file_name, bytes / 1024 / 1024 AS size_mb,
       autoextensible, increment_by, maxbytes / 1024 / 1024 AS max_mb
FROM dba_data_files
WHERE tablespace_name IN ('PARK_DATA', 'PARK_IDX')
UNION ALL
SELECT tablespace_name, file_name, bytes / 1024 / 1024,
       autoextensible, increment_by, maxbytes / 1024 / 1024
FROM dba_temp_files
WHERE tablespace_name = 'PARK_TEMP'
ORDER BY tablespace_name;

SELECT log_mode
FROM v$database;

