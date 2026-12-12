-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Returns Y when a date matches HOLIDAYS, regardless of its stored time.
CREATE OR REPLACE FUNCTION fn_is_public_holiday (
  p_check_date IN DATE DEFAULT TRUNC(SYSDATE)
) RETURN CHAR
IS
  l_count PLS_INTEGER;
BEGIN
  IF p_check_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20002, 'A date is required for the holiday check.');
  END IF;

  SELECT COUNT(*)
    INTO l_count
    FROM holidays
   WHERE holiday_date >= TRUNC(p_check_date)
     AND holiday_date < TRUNC(p_check_date) + 1;

  RETURN CASE WHEN l_count > 0 THEN 'Y' ELSE 'N' END;
END fn_is_public_holiday;
/

