-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
CREATE OR REPLACE PACKAGE BODY pkg_audit AS
  PROCEDURE log_attempt (
    p_table_name IN audit_log.table_name%TYPE,
    p_operation  IN audit_log.operation%TYPE,
    p_result     IN audit_log.result%TYPE,
    p_details    IN audit_log.details%TYPE DEFAULT NULL
  )
  IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO audit_log (
      table_name, operation, changed_by, changed_at, result, details
    ) VALUES (
      UPPER(p_table_name), UPPER(p_operation), SYS_CONTEXT('USERENV', 'SESSION_USER'),
      SYSTIMESTAMP, UPPER(p_result), p_details
    );
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END log_attempt;
END pkg_audit;
/

