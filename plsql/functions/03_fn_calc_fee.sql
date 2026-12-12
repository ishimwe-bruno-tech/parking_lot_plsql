-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Billing rule: round chargeable hours up; cap each full/partial 24-hour block.
CREATE OR REPLACE FUNCTION fn_calc_fee (
  p_entry_time  IN TIMESTAMP,
  p_exit_time   IN TIMESTAMP,
  p_vehicle_type IN rates.vehicle_type%TYPE
) RETURN NUMBER
IS
  l_rate        rates.rate_per_hour%TYPE;
  l_free        rates.free_minutes%TYPE;
  l_daily_cap   rates.daily_cap%TYPE;
  l_elapsed_min NUMBER;
  l_full_days   NUMBER;
  l_rem_minutes NUMBER;
  l_fee         NUMBER(12,2);
BEGIN
  IF p_entry_time IS NULL OR p_exit_time IS NULL THEN
    RAISE_APPLICATION_ERROR(-20010, 'Entry and exit timestamps are required to calculate a fee.');
  END IF;

  IF p_exit_time < p_entry_time THEN
    RAISE_APPLICATION_ERROR(-20011, 'Exit time cannot be earlier than entry time.');
  END IF;

  SELECT rate_per_hour, free_minutes, daily_cap
    INTO l_rate, l_free, l_daily_cap
    FROM rates
   WHERE vehicle_type = p_vehicle_type
     AND active_flag = 'Y';

  l_elapsed_min :=
    EXTRACT(DAY FROM (p_exit_time - p_entry_time)) * 1440
    + EXTRACT(HOUR FROM (p_exit_time - p_entry_time)) * 60
    + EXTRACT(MINUTE FROM (p_exit_time - p_entry_time))
    + EXTRACT(SECOND FROM (p_exit_time - p_entry_time)) / 60;

  IF l_elapsed_min <= l_free THEN
    RETURN 0;
  END IF;

  l_elapsed_min := l_elapsed_min - l_free;
  l_full_days := FLOOR(l_elapsed_min / 1440);
  l_rem_minutes := MOD(l_elapsed_min, 1440);
  l_fee := l_full_days * l_daily_cap
         + LEAST(l_daily_cap, l_rate * CEIL(l_rem_minutes / 60));

  RETURN ROUND(l_fee, 2);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20012, 'No active tariff is configured for vehicle type ' || p_vehicle_type || '.');
  WHEN TOO_MANY_ROWS THEN
    RAISE_APPLICATION_ERROR(-20013, 'More than one active tariff exists for vehicle type ' || p_vehicle_type || '.');
END fn_calc_fee;
/

