-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- STOP: Populate the source-to-target mapping after inspecting the real CSV.
-- Date/number cleanup cannot be authored correctly without verified source column names.
SET SERVEROUTPUT ON
BEGIN
  RAISE_APPLICATION_ERROR(
    -20990,
    'Cleaning is not configured: verify the source schema and document each conversion before running.'
  );
END;
/

