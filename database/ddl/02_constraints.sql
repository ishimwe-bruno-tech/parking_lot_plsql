-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Run after 01_create_tables.sql in c_28968_bruno_parking_db.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

ALTER TABLE parking_lots ADD CONSTRAINT pk_parking_lots PRIMARY KEY (lot_id);
ALTER TABLE parking_lots ADD CONSTRAINT ck_parking_lots_capacity CHECK (capacity > 0);
ALTER TABLE parking_lots ADD CONSTRAINT ck_parking_lots_occupied CHECK (occupied_spaces >= 0 AND occupied_spaces <= capacity);

ALTER TABLE rates ADD CONSTRAINT pk_rates PRIMARY KEY (rate_id);
ALTER TABLE rates ADD CONSTRAINT uq_rates_vehicle_type UNIQUE (vehicle_type);
ALTER TABLE rates ADD CONSTRAINT ck_rates_vehicle_type CHECK (vehicle_type = UPPER(TRIM(vehicle_type)));
ALTER TABLE rates ADD CONSTRAINT ck_rates_rate_per_hour CHECK (rate_per_hour > 0);
ALTER TABLE rates ADD CONSTRAINT ck_rates_free_minutes CHECK (free_minutes >= 0);
ALTER TABLE rates ADD CONSTRAINT ck_rates_daily_cap CHECK (daily_cap > 0);
ALTER TABLE rates ADD CONSTRAINT ck_rates_active_flag CHECK (active_flag IN ('Y', 'N'));

ALTER TABLE vehicles ADD CONSTRAINT pk_vehicles PRIMARY KEY (vehicle_id);
ALTER TABLE vehicles ADD CONSTRAINT uq_vehicles_plate_number UNIQUE (plate_number);
ALTER TABLE vehicles ADD CONSTRAINT ck_vehicles_plate_number
  CHECK (REGEXP_LIKE(plate_number, '^[A-Z0-9-]{2,20}$'));
ALTER TABLE vehicles ADD CONSTRAINT fk_vehicles_rates FOREIGN KEY (vehicle_type)
  REFERENCES rates (vehicle_type);

ALTER TABLE attendants ADD CONSTRAINT pk_attendants PRIMARY KEY (attendant_id);
ALTER TABLE attendants ADD CONSTRAINT uq_attendants_phone UNIQUE (phone);
ALTER TABLE attendants ADD CONSTRAINT ck_attendants_active_flag CHECK (active_flag IN ('Y', 'N'));

ALTER TABLE parking_sessions ADD CONSTRAINT pk_parking_sessions PRIMARY KEY (session_id);
ALTER TABLE parking_sessions ADD CONSTRAINT fk_sessions_vehicles FOREIGN KEY (vehicle_id)
  REFERENCES vehicles (vehicle_id);
ALTER TABLE parking_sessions ADD CONSTRAINT fk_sessions_lots FOREIGN KEY (lot_id)
  REFERENCES parking_lots (lot_id);
ALTER TABLE parking_sessions ADD CONSTRAINT fk_sessions_attendants FOREIGN KEY (attendant_id)
  REFERENCES attendants (attendant_id) ON DELETE SET NULL;
ALTER TABLE parking_sessions ADD CONSTRAINT ck_sessions_exit_time
  CHECK (exit_time IS NULL OR exit_time >= entry_time);
ALTER TABLE parking_sessions ADD CONSTRAINT ck_sessions_fee CHECK (fee IS NULL OR fee >= 0);
ALTER TABLE parking_sessions ADD CONSTRAINT ck_sessions_status CHECK (
  (status = 'ACTIVE' AND exit_time IS NULL AND fee IS NULL)
  OR (status = 'COMPLETED' AND exit_time IS NOT NULL AND fee IS NOT NULL)
);

ALTER TABLE payments ADD CONSTRAINT pk_payments PRIMARY KEY (payment_id);
ALTER TABLE payments ADD CONSTRAINT uq_payments_session_id UNIQUE (session_id);
ALTER TABLE payments ADD CONSTRAINT fk_payments_sessions FOREIGN KEY (session_id)
  REFERENCES parking_sessions (session_id) ON DELETE CASCADE;
ALTER TABLE payments ADD CONSTRAINT ck_payments_amount CHECK (amount >= 0);
ALTER TABLE payments ADD CONSTRAINT ck_payments_method CHECK (method IN ('CASH', 'MOMO'));

ALTER TABLE alerts ADD CONSTRAINT pk_alerts PRIMARY KEY (alert_id);
ALTER TABLE alerts ADD CONSTRAINT fk_alerts_lots FOREIGN KEY (lot_id)
  REFERENCES parking_lots (lot_id) ON DELETE SET NULL;

ALTER TABLE holidays ADD CONSTRAINT pk_holidays PRIMARY KEY (holiday_id);
ALTER TABLE holidays ADD CONSTRAINT uq_holidays_date UNIQUE (holiday_date);

ALTER TABLE audit_log ADD CONSTRAINT pk_audit_log PRIMARY KEY (log_id);
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_log_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE'));
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_log_result CHECK (result IN ('ALLOWED', 'DENIED'));

