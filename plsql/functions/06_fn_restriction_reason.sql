-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Returns NULL when changes are allowed on the date, otherwise a plain sentence
-- that says why they are denied. Uses the same rule as fn_is_restricted_day
-- (Monday to Friday, or a date listed in HOLIDAYS) without NLS-dependent names.
CREATE OR REPLACE FUNCTION fn_restriction_reason (
  p_check_date IN DATE DEFAULT TRUNC(SYSDATE)
) RETURN VARCHAR2
IS
  l_holiday_name holidays.holiday_name%TYPE;
BEGIN
  IF p_check_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20003, 'A date is required for the restriction check.');
  END IF;

  IF fn_is_public_holiday(p_check_date) = 'Y' THEN
    SELECT MIN(holiday_name)
      INTO l_holiday_name
      FROM holidays
     WHERE holiday_date >= TRUNC(p_check_date)
       AND holiday_date < TRUNC(p_check_date) + 1;
    RETURN 'Changes are denied today: public holiday (' || l_holiday_name || ').';
  END IF;

  IF TRUNC(p_check_date) - TRUNC(p_check_date, 'IW') BETWEEN 0 AND 4 THEN
    RETURN 'Changes are denied on weekdays (Monday to Friday).';
  END IF;

  RETURN NULL;
END fn_restriction_reason;
/
