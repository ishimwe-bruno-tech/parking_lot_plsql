-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run in the student's own PDB after PKG_PARKING and ALERTS compile.
BEGIN
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_PARKING_OCCUPANCY_ALERTS',
    job_type        => 'PLSQL_BLOCK',
    job_action      => 'DECLARE l_count PLS_INTEGER; BEGIN pkg_parking.prc_occupancy_alerts(l_count); COMMIT; END;',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=HOURLY;INTERVAL=1',
    enabled         => TRUE,
    auto_drop       => FALSE,
    comments        => 'Creates alerts for near-full lots and long-stay sessions.'
  );
END;
/

SELECT job_name, enabled, state, repeat_interval, last_start_date, next_run_date
FROM user_scheduler_jobs
WHERE job_name = 'JOB_PARKING_OCCUPANCY_ALERTS';

