-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Uses calendar boundaries rather than hard-coded month/year values.
CREATE OR REPLACE FUNCTION fn_is_upcoming_month_holiday (
  p_check_date IN DATE,
  p_as_of_date IN DATE DEFAULT TRUNC(SYSDATE)
) RETURN CHAR
IS
  l_month_start DATE;
  l_next_month_start DATE;
BEGIN
  IF p_check_date IS NULL OR p_as_of_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20004, 'Both the check date and reference date are required.');
  END IF;

  l_month_start := ADD_MONTHS(TRUNC(p_as_of_date, 'MM'), 1);
  l_next_month_start := ADD_MONTHS(l_month_start, 1);

  IF TRUNC(p_check_date) >= l_month_start
     AND TRUNC(p_check_date) < l_next_month_start
     AND fn_is_public_holiday(p_check_date) = 'Y' THEN
    RETURN 'Y';
  END IF;

  RETURN 'N';
END fn_is_upcoming_month_holiday;
/

