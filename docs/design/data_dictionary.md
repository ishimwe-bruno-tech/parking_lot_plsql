# Data dictionary and relationship decisions

The Oracle DDL is authoritative. The source-dependent staging mapping is intentionally pending until the official file is downloaded and inspected. PK columns use generated numeric identities; source IDs, if present, should be preserved separately as source identifiers rather than assumed to be unique business keys.

## PARKING_LOTS

Stores one facility and its configured physical capacity.

| Column | Type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| lot_id | NUMBER(10) | No | PK identity | Stable internal key for the parking facility. |
| lot_name | VARCHAR2(100) | No | NOT NULL | Human-readable lot name used by staff and reports. |
| location | VARCHAR2(200) | No | NOT NULL | Location displayed in operational reports. |
| capacity | NUMBER(6) | No | CHECK > 0 | Maximum admitted occupancy. |
| occupied_spaces | NUMBER(6) | No | DEFAULT 0; CHECK >= 0 | Current occupied count maintained by session triggers. |
| created_at | TIMESTAMP | No | DEFAULT SYSTIMESTAMP | Creation time for configuration history. |

## RATES

Stores a tariff per vehicle type, separate from vehicle and session records.

| Column | Type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| rate_id | NUMBER(10) | No | PK identity | Stable tariff row key. |
| vehicle_type | VARCHAR2(30) | No | UQ; NOT NULL; uppercase check | Business key used to select the applicable tariff; uppercase form keeps lookups consistent. |
| rate_per_hour | NUMBER(10,2) | No | CHECK > 0 | Hourly rate in the project's chosen currency. |
| free_minutes | NUMBER(5) | No | DEFAULT 0; CHECK >= 0 | Grace period before charging starts. |
| daily_cap | NUMBER(10,2) | No | CHECK > 0 | Maximum charge within each 24-hour billing block. |
| active_flag | CHAR(1) | No | DEFAULT 'Y'; CHECK Y/N | Allows retiring a tariff without deleting history. |

## VEHICLES

Stores known vehicles; the plate is unique after trimming and case normalization.

| Column | Type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| vehicle_id | NUMBER(10) | No | PK identity | Stable internal vehicle key. |
| plate_number | VARCHAR2(20) | No | NOT NULL; unique; format check; unique normalized index | Supports lookup at entry/exit; accepts 2–20 letters, digits or hyphens and does not store owner data in each visit. |
| vehicle_type | VARCHAR2(30) | No | FK → RATES.vehicle_type | Selects the current tariff without duplicating rate values. |
| owner_phone | VARCHAR2(30) | Yes | — | Optional contact detail; not required for parking operations. |
| created_at | TIMESTAMP | No | DEFAULT SYSTIMESTAMP | First registration time. |

## ATTENDANTS

Stores staff who process gate events.

| Column | Type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| attendant_id | NUMBER(10) | No | PK identity | Stable employee key. |
| full_name | VARCHAR2(100) | No | NOT NULL | Identifies the attendant in internal records. |
| phone | VARCHAR2(30) | Yes | UQ when present | Optional contact and duplicate prevention. |
| active_flag | CHAR(1) | No | DEFAULT 'Y'; CHECK Y/N | Allows deactivation without deleting linked sessions. |

## PARKING_SESSIONS

Stores one vehicle visit, its start/end timestamps and calculated fee.

| Column | Type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| session_id | NUMBER(10) | No | PK identity | Stable key used at exit and payment. |
| vehicle_id | NUMBER(10) | No | FK → VEHICLES.vehicle_id | Identifies the vehicle for this visit. |
| lot_id | NUMBER(10) | No | FK → PARKING_LOTS.lot_id | Identifies the facility where the visit occurred. |
| attendant_id | NUMBER(10) | Yes | FK → ATTENDANTS.attendant_id ON DELETE SET NULL | Preserves visit history when an attendant is removed. |
| entry_time | TIMESTAMP | No | DEFAULT SYSTIMESTAMP | Recorded arrival time. |
| exit_time | TIMESTAMP | Yes | CHECK exit >= entry | Null while the vehicle remains parked. |
| fee | NUMBER(10,2) | Yes | CHECK fee >= 0 | Calculated fee; null until exit is processed. |
| status | VARCHAR2(12) | No | DEFAULT 'ACTIVE'; CHECK | Distinguishes active from completed visits. |

An active-only unique function-based index ensures a vehicle cannot have two open sessions. Normal deletion of sessions is not part of operations.

## PAYMENTS

Stores money received for a completed session.

| Column | Type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| payment_id | NUMBER(10) | No | PK identity | Stable payment key. |
| session_id | NUMBER(10) | No | UQ; FK → PARKING_SESSIONS.session_id ON DELETE CASCADE | One payment per session; a payment is dependent on its session. |
| amount | NUMBER(10,2) | No | CHECK amount >= 0 | Amount received for the completed visit. |
| pay_date | TIMESTAMP | No | DEFAULT SYSTIMESTAMP | Time payment was recorded. |
| method | VARCHAR2(10) | No | CHECK CASH/MOMO | Supports the payment methods in the proposal. |

## ALERTS, HOLIDAYS, AUDIT_LOG and STG_AUSTIN_RAW

| Table / column | Type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| ALERTS.alert_id | NUMBER(10) | No | PK identity | Stable manager notice key. |
| ALERTS.lot_id | NUMBER(10) | Yes | FK → PARKING_LOTS ON DELETE SET NULL | Retains the alert if a lot configuration is retired. |
| ALERTS.message | VARCHAR2(500) | No | NOT NULL | Explains the condition requiring manager attention. |
| ALERTS.created_at | TIMESTAMP | No | DEFAULT SYSTIMESTAMP | Time the scheduler created the notice. |
| HOLIDAYS.holiday_id | NUMBER(10) | No | PK identity | Stable holiday record key. |
| HOLIDAYS.holiday_date | DATE | No | UQ; NOT NULL | The calendar date used by rule checks. |
| HOLIDAYS.holiday_name | VARCHAR2(150) | No | NOT NULL | Descriptive public holiday name. |
| AUDIT_LOG.log_id | NUMBER(10) | No | PK identity | Stable audit event key. |
| AUDIT_LOG.table_name | VARCHAR2(30) | No | NOT NULL | Table on which an attempt occurred. |
| AUDIT_LOG.operation | VARCHAR2(10) | No | CHECK INSERT/UPDATE/DELETE | Operation attempted. |
| AUDIT_LOG.changed_by | VARCHAR2(128) | No | NOT NULL | Oracle session user for attribution. |
| AUDIT_LOG.changed_at | TIMESTAMP | No | DEFAULT SYSTIMESTAMP | Time of the attempt. |
| AUDIT_LOG.result | VARCHAR2(10) | No | CHECK ALLOWED/DENIED | Outcome of a policy check. |
| AUDIT_LOG.details | VARCHAR2(500) | Yes | — | Optional context; do not store passwords or sensitive values. |
| STG_AUSTIN_RAW.source_row_number | VARCHAR2(30) | Yes | — | Optional source row locator, held as text during raw import. |
| STG_AUSTIN_RAW.raw_record | CLOB | Yes | — | Unparsed source record kept as text until its real fields are mapped. |

## Referential action decision table

| FK name | Child | Parent | Rule | Reason |
|---|---|---|---|---|
| fk_vehicles_rates | VEHICLES | RATES | NO ACTION | Do not remove a vehicle type while vehicles still use its tariff. |
| fk_sessions_vehicles | PARKING_SESSIONS | VEHICLES | NO ACTION | Vehicle visit history must not be deleted with a vehicle. |
| fk_sessions_lots | PARKING_SESSIONS | PARKING_LOTS | NO ACTION | A lot with recorded sessions cannot be removed. |
| fk_sessions_attendants | PARKING_SESSIONS | ATTENDANTS | ON DELETE SET NULL | Preserve session history if a staff record is removed. |
| fk_payments_sessions | PAYMENTS | PARKING_SESSIONS | ON DELETE CASCADE | A payment row cannot exist without its session. |
| fk_alerts_lots | ALERTS | PARKING_LOTS | ON DELETE SET NULL | Keep the alert if its lot configuration is retired. |

Oracle does not support `ON UPDATE CASCADE`. Primary keys are generated surrogate IDs and are not edited during normal operation. If a correction is necessary, perform a controlled migration that updates dependent keys in one transaction while constraints are deferred where supported, then validate all foreign keys; do not rely on an automatic cascade.

