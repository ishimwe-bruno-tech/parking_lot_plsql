-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- First run: python database/dml/05_staging_load.py from the project root.
-- That helper reads the unchanged CSV and creates a generated SQL script with text JSON rows.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE
@database\dml\05_staging_load.generated.sql

