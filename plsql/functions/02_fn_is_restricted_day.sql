-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- The trigger policy blocks weekdays and dates listed in HOLIDAYS.
CREATE OR REPLACE FUNCTION fn_is_restricted_day (
  p_check_date IN DATE DEFAULT TRUNC(SYSDATE)
) RETURN CHAR
IS
BEGIN
  IF p_check_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20003, 'A date is required for the restriction check.');
  END IF;

  IF TRUNC(p_check_date) - TRUNC(p_check_date, 'IW') BETWEEN 0 AND 4
     OR fn_is_public_holiday(p_check_date) = 'Y' THEN
    RETURN 'Y';
  END IF;

  RETURN 'N';
END fn_is_restricted_day;
/

