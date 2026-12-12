-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run as SYSDBA; this script checks only and does not change archive mode.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- ARCHIVELOG is a CDB-level redo-log mode, not a per-PDB setting.
-- A PDB shares its CDB's redo stream and cannot independently switch modes.
-- Changing the mode requires SYSDBA access and a CDB restart.
-- Never change archive mode on a shared lab server.
-- Local-only change sequence (SYSDBA, after a backup): SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT; ALTER DATABASE ARCHIVELOG; ALTER DATABASE OPEN;
-- Do not uncomment or run those commands on a shared environment.
ARCHIVE LOG LIST

