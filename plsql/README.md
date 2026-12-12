# PL/SQL design notes

## What belongs in the database

The database owns entry/exit transitions, capacity enforcement, fee calculation, payment/session consistency, and audit records. Keeping these rules in Oracle means every client is subject to the same constraints and triggers; a UI cannot bypass them by implementing a different fee or capacity rule.

## Subprograms

| Subprogram | Business problem | Parameters / result |
|---|---|---|
| `prc_register_entry` | Registers an unknown vehicle when needed and opens a session only when the lot has capacity. | Plate, vehicle type, lot ID and optional attendant ID in; session ID out. |
| `prc_register_exit` | Closes an active session, calculates its fee and records payment as one transaction unit. | Session ID and payment method in; payment ID out. |
| `prc_revenue_report` | Provides revenue by lot and vehicle type for a date interval. | Start/end timestamps in; `SYS_REFCURSOR` out. |
| `prc_occupancy_alerts` | Creates manager alerts for near-full lots and long-stay vehicles. | Alert count out; package thresholds have defaults. |
| `fn_calc_fee` | Applies free minutes, hourly rounding and a daily cap per 24-hour block. | Entry, exit and vehicle type in; fee out. |
| `fn_available_spaces` | Gives the gate process the current number of free spaces. | Lot ID in; free-space count out. |
| `fn_is_public_holiday`, `fn_is_restricted_day`, `fn_is_upcoming_month_holiday` | Applies and tests the Phase VI calendar policy without NLS-dependent day names; uses calculated next-month boundaries. | Check date in; `Y`/`N` out. |

`PKG_PARKING` groups the parking business operations; its plate-normalization helper stays private. `PKG_AUDIT` keeps autonomous audit writes in one place.

## Data types and changing values

Parameters that represent table columns use `%TYPE`, so a compatible column-size/type change is reflected at compile time. Currency rates, free minutes, caps, capacity and vehicle types are stored in tables rather than embedded in calculations. Alert thresholds and long-stay hours are parameters with defaults so the operator can choose approved values.

The project uses generated numeric primary keys; they should not be changed after creation. Tariff changes should update or retire rate rows through controlled maintenance. Use a migration to alter a primary key and its references; Oracle does not provide `ON UPDATE CASCADE`.

## Exceptions and transactions

Business errors use `RAISE_APPLICATION_ERROR` with actionable messages. Missing rows, duplicate registrations, invalid fee intervals, unknown tariff types, invalid payment methods and full lots are handled at the point where they occur. Unexpected errors are re-raised rather than converted to success-shaped results.

`prc_register_entry` and `prc_register_exit` establish savepoints and roll back their own partial work on failure. They do not commit: the calling application or script commits the complete user operation, allowing it to coordinate a larger transaction. The scheduler job commits its own alert batch after the procedure returns.

## Cursor and bulk processing

`PKG_PARKING.PRC_OCCUPANCY_ALERTS` uses an explicit cursor and `BULK COLLECT ... LIMIT` followed by `FORALL` to insert alerts in batches. This reduces PL/SQL-to-SQL context switching when many lots or long-stay sessions need notices.

## Analytic queries

See `analytics/01_parking_analytics.sql`. The analyses rank high-revenue lots, compare daily revenue with the previous day, compute a running revenue total, and rank busy entry hours. Each result is intended to inform staffing, capacity planning or tariff review.

## Naming convention

`prc_` procedure, `fn_` function, `pkg_` package, `trg_` trigger, `c_` explicit cursor, `p_` parameter, `l_` local variable, `e_` named exception, `pk_/fk_/uq_/ck_/idx_/vw_` database object. Consistent prefixes make ownership and usage visible in SQL Developer and error reports.

## Compilation and security

Compile in this order: tables/constraints/indexes/views; functions; `PKG_AUDIT`; `PKG_PARKING` specification/body; occupancy and policy/audit triggers; standalone procedure wrappers. Check `USER_OBJECTS` and `USER_ERRORS` after compilation. A compile warning/error is not evidence that an object is ready.

Procedures use static SQL and bind parameters; no user input is concatenated into executable SQL. `prc_register_entry` validates plate characters and normalizes case/whitespace. `prc_revenue_report` opens a static cursor with bound date parameters. Database roles grant application users package execution and safe views rather than direct table DML.

The audit package uses an autonomous transaction so a trigger can commit a `DENIED` attempt before raising an error that rolls back the business statement. Oracle privilege failures happen before table triggers execute; capture those with Oracle auditing (`UNIFIED_AUDIT_TRAIL` or the configured audit trail), not by claiming that a table trigger saw them.

