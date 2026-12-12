-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Weekday/holiday denials are autonomously audited before the DML is rejected.
CREATE OR REPLACE TRIGGER trg_lots_policy
BEFORE INSERT OR UPDATE OR DELETE ON parking_lots
BEGIN
  IF fn_is_restricted_day(TRUNC(SYSDATE)) = 'Y' THEN
    pkg_audit.log_attempt('PARKING_LOTS',
      CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
      'DENIED', 'DML is not permitted on weekdays or listed public holidays.');
    RAISE_APPLICATION_ERROR(-20001, 'Parking-lot changes are denied on weekdays and public holidays.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_lots_audit
AFTER INSERT OR UPDATE OR DELETE ON parking_lots
BEGIN
  pkg_audit.log_attempt('PARKING_LOTS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
    'ALLOWED', 'Statement passed the calendar restriction.');
END;
/

CREATE OR REPLACE TRIGGER trg_rates_policy
BEFORE INSERT OR UPDATE OR DELETE ON rates
BEGIN
  IF fn_is_restricted_day(TRUNC(SYSDATE)) = 'Y' THEN
    pkg_audit.log_attempt('RATES',
      CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
      'DENIED', 'DML is not permitted on weekdays or listed public holidays.');
    RAISE_APPLICATION_ERROR(-20001, 'Rate changes are denied on weekdays and public holidays.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_rates_audit
AFTER INSERT OR UPDATE OR DELETE ON rates
BEGIN
  pkg_audit.log_attempt('RATES',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
    'ALLOWED', 'Statement passed the calendar restriction.');
END;
/

CREATE OR REPLACE TRIGGER trg_vehicles_policy
BEFORE INSERT OR UPDATE OR DELETE ON vehicles
BEGIN
  IF fn_is_restricted_day(TRUNC(SYSDATE)) = 'Y' THEN
    pkg_audit.log_attempt('VEHICLES',
      CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
      'DENIED', 'DML is not permitted on weekdays or listed public holidays.');
    RAISE_APPLICATION_ERROR(-20001, 'Vehicle changes are denied on weekdays and public holidays.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_vehicles_audit
AFTER INSERT OR UPDATE OR DELETE ON vehicles
BEGIN
  pkg_audit.log_attempt('VEHICLES',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
    'ALLOWED', 'Statement passed the calendar restriction.');
END;
/

CREATE OR REPLACE TRIGGER trg_attendants_policy
BEFORE INSERT OR UPDATE OR DELETE ON attendants
BEGIN
  IF fn_is_restricted_day(TRUNC(SYSDATE)) = 'Y' THEN
    pkg_audit.log_attempt('ATTENDANTS',
      CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
      'DENIED', 'DML is not permitted on weekdays or listed public holidays.');
    RAISE_APPLICATION_ERROR(-20001, 'Attendant changes are denied on weekdays and public holidays.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_attendants_audit
AFTER INSERT OR UPDATE OR DELETE ON attendants
BEGIN
  pkg_audit.log_attempt('ATTENDANTS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
    'ALLOWED', 'Statement passed the calendar restriction.');
END;
/

CREATE OR REPLACE TRIGGER trg_payments_policy
BEFORE INSERT OR UPDATE OR DELETE ON payments
BEGIN
  IF fn_is_restricted_day(TRUNC(SYSDATE)) = 'Y' THEN
    pkg_audit.log_attempt('PAYMENTS',
      CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
      'DENIED', 'DML is not permitted on weekdays or listed public holidays.');
    RAISE_APPLICATION_ERROR(-20001, 'Payment changes are denied on weekdays and public holidays.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_payments_audit
AFTER INSERT OR UPDATE OR DELETE ON payments
BEGIN
  pkg_audit.log_attempt('PAYMENTS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
    'ALLOWED', 'Statement passed the calendar restriction.');
END;
/

CREATE OR REPLACE TRIGGER trg_holidays_policy
BEFORE INSERT OR UPDATE OR DELETE ON holidays
BEGIN
  IF fn_is_restricted_day(TRUNC(SYSDATE)) = 'Y' THEN
    pkg_audit.log_attempt('HOLIDAYS',
      CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
      'DENIED', 'DML is not permitted on weekdays or listed public holidays.');
    RAISE_APPLICATION_ERROR(-20001, 'Holiday-calendar changes are denied on weekdays and public holidays.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_holidays_audit
AFTER INSERT OR UPDATE OR DELETE ON holidays
BEGIN
  pkg_audit.log_attempt('HOLIDAYS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
    'ALLOWED', 'Statement passed the calendar restriction.');
END;
/

-- ALERTS are system-generated scheduler output, not employee-maintained input.
-- Audit their successful DML without blocking the scheduled alert job.
CREATE OR REPLACE TRIGGER trg_alerts_audit
AFTER INSERT OR UPDATE OR DELETE ON alerts
BEGIN
  pkg_audit.log_attempt('ALERTS',
    CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END,
    'ALLOWED', 'System alert statement completed.');
END;
/

-- A compound trigger avoids row-level restriction checks firing repeatedly
-- and records one allowed/denied audit event per parking-session statement.
CREATE OR REPLACE TRIGGER trg_sessions_policy_audit
FOR INSERT OR UPDATE OR DELETE ON parking_sessions
COMPOUND TRIGGER
  TYPE t_session_ids IS TABLE OF parking_sessions.session_id%TYPE INDEX BY PLS_INTEGER;
  g_session_ids t_session_ids;
  g_row_count PLS_INTEGER := 0;
  g_operation audit_log.operation%TYPE;

  BEFORE STATEMENT IS
  BEGIN
    g_operation := CASE
      WHEN INSERTING THEN 'INSERT'
      WHEN UPDATING THEN 'UPDATE'
      ELSE 'DELETE'
    END;

    IF fn_is_restricted_day(TRUNC(SYSDATE)) = 'Y' THEN
      pkg_audit.log_attempt('PARKING_SESSIONS', g_operation, 'DENIED',
        'DML is not permitted on weekdays or listed public holidays.');
      RAISE_APPLICATION_ERROR(-20001, 'Parking-session changes are denied on weekdays and public holidays.');
    END IF;
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_row_count := g_row_count + 1;
    IF DELETING THEN
      g_session_ids(g_row_count) := :OLD.session_id;
    ELSE
      g_session_ids(g_row_count) := :NEW.session_id;
    END IF;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    IF g_row_count = 0 THEN
      pkg_audit.log_attempt('PARKING_SESSIONS', g_operation, 'ALLOWED',
        'Statement passed the calendar restriction; no rows matched.');
    ELSE
      FOR i IN 1 .. g_row_count LOOP
        pkg_audit.log_attempt('PARKING_SESSIONS', g_operation, 'ALLOWED',
          'Statement passed the calendar restriction; session_id=' || g_session_ids(i));
      END LOOP;
    END IF;
  END AFTER STATEMENT;
END trg_sessions_policy_audit;
/

