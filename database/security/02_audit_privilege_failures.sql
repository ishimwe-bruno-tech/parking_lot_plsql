-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Requires the database auditing privilege; check the configured audit mode first.
-- Table triggers cannot run when Oracle rejects a statement for missing privileges.
AUDIT INSERT, UPDATE, DELETE ON parking_lots BY ACCESS WHENEVER NOT SUCCESSFUL;
AUDIT INSERT, UPDATE, DELETE ON vehicles BY ACCESS WHENEVER NOT SUCCESSFUL;
AUDIT INSERT, UPDATE, DELETE ON parking_sessions BY ACCESS WHENEVER NOT SUCCESSFUL;
AUDIT INSERT, UPDATE, DELETE ON payments BY ACCESS WHENEVER NOT SUCCESSFUL;

