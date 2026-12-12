-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE PACKAGE pkg_audit AS
  PROCEDURE log_attempt (
    p_table_name IN audit_log.table_name%TYPE,
    p_operation  IN audit_log.operation%TYPE,
    p_result     IN audit_log.result%TYPE,
    p_details    IN audit_log.details%TYPE DEFAULT NULL
  );
END pkg_audit;
/

