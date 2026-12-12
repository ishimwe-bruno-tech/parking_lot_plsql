-- Student: Ishimwe NZAYIZERA Bruno | ID: 28968 | Group: C
-- Project: Parking Lot Entry, Fee and Occupancy System
-- Indexes are placed in the Phase III index tablespace.
SET ECHO ON
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE UNIQUE INDEX uq_vehicles_plate_normalized
  ON vehicles (UPPER(TRIM(plate_number))) TABLESPACE park_idx;

CREATE INDEX idx_vehicles_vehicle_type
  ON vehicles (vehicle_type) TABLESPACE park_idx;

CREATE INDEX idx_sessions_vehicle_id
  ON parking_sessions (vehicle_id) TABLESPACE park_idx;

CREATE INDEX idx_sessions_lot_id
  ON parking_sessions (lot_id) TABLESPACE park_idx;

CREATE INDEX idx_sessions_attendant_id
  ON parking_sessions (attendant_id) TABLESPACE park_idx;

CREATE INDEX idx_sessions_lot_status_entry
  ON parking_sessions (lot_id, status, entry_time) TABLESPACE park_idx;

CREATE UNIQUE INDEX uq_sessions_one_active_vehicle
  ON parking_sessions (CASE WHEN status = 'ACTIVE' THEN vehicle_id END)
  TABLESPACE park_idx;

CREATE INDEX idx_payments_pay_date
  ON payments (pay_date) TABLESPACE park_idx;

CREATE INDEX idx_alerts_lot_created
  ON alerts (lot_id, created_at) TABLESPACE park_idx;

CREATE INDEX idx_audit_log_changed_at
  ON audit_log (changed_at) TABLESPACE park_idx;

