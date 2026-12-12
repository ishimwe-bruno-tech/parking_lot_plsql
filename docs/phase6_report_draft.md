# Phase VI – Advanced Programming and Auditing (draft)

**Student:** Ishimwe NZAYIZERA Bruno | **ID:** 28968 | **Group:** C  
**Project:** Parking Lot Entry, Fee and Occupancy System

> Draft only. Run the scripts on the student's PDB, insert the screenshots, record actual TKPROF values and replace the feedback prompts before exporting this report to the required PDF.

## 1. Holidays

`HOLIDAYS` stores holiday dates and names. `fn_is_public_holiday` compares a tested date with the calendar day, including records that contain a time component. `fn_is_upcoming_month_holiday` computes the first day of the month after the reference date with `ADD_MONTHS(TRUNC(date, 'MM'), 1)` and uses the next month boundary as an exclusive end. This calculation handles December-to-January rollover and different month lengths without hard-coded month or year values. The transaction policy checks whether the actual database date is a weekday or a listed holiday; populate the holiday table from a verified calendar before relying on holiday enforcement.

## 2. Triggers

Simple statement triggers apply the calendar restriction and record outcomes on the protected reference/transaction tables. The `PARKING_SESSIONS` compound trigger checks once before the statement, captures changed session IDs per row, and writes allowed audit events after the statement succeeds. This retains row context until statement completion and avoids logging a successful session row if a multi-row statement is rolled back. The separate capacity trigger locks the lot row, rejects a full lot, and updates occupancy transactionally.

## 3. Auditing denied work

`PKG_AUDIT.LOG_ATTEMPT` is an autonomous transaction: it inserts the denial record and commits before the policy trigger raises an application error. The caller's failed DML therefore rolls back without rolling back its audit record. Test with the same database user shown in `AUDIT_LOG.CHANGED_BY`. A privilege failure occurs before table triggers run; `database/security/02_audit_privilege_failures.sql` enables Oracle audit records for that separate case.

## 4. Performance

No SQL Trace or TKPROF results have been generated in this environment. After running `trace/run_trace_transactions.sql`, record the actual parse, execute, fetch, CPU and elapsed values for both `.prf` files here:

| Transaction | Parse count / time | Execute count / time | Fetch count / time | Interpretation |
|---|---|---|---|---|
| Daily revenue report | _Insert measured result_ | _Insert measured result_ | _Insert measured result_ | _Explain measured difference_ |
| Lot availability lookup | _Insert measured result_ | _Insert measured result_ | _Insert measured result_ | _Explain measured difference_ |

Do not infer performance from query complexity alone. Use the actual execution plans and trace output to decide whether an index or query change is justified.

## 5. Access control

`PARKING_CLERK_ROLE` receives package execution and read access to selected operational views; it receives no direct table DML grants. `PARKING_MANAGER_ROLE` can read reporting views, holidays and the application audit log. Users without the required object privilege are rejected by Oracle. Verify roles and grants in the PDB, and show an unsuccessful direct DML attempt.

## 6. SQL injection

The procedures use static SQL and parameter values; report date filters are bound through a static ref cursor. Plate values are normalized and checked against the allowed character/length rule. The test passes a SQL-looking plate value to the procedure and expects it to be treated as data and rejected by validation, not executed as SQL. No dynamic SQL is used in the current implementation.

## 7. Testing

The date functions accept an explicit test date, so weekday/weekend and month/year rollover behavior can be checked on an ordinary weekday. The trigger evaluates `TRUNC(SYSDATE)`, so its actual allow/deny behavior must also be demonstrated on a real weekday, weekend and a date already stored in `HOLIDAYS`. Record which calendar dates were used and capture the actual error and audit rows. Do not claim a simulated date-function test proves that a trigger ran on that date.

## 8. Feedback

Write this section in your own words after completing the lab:

- What worked well: _Describe your own observations._
- What was difficult: _Describe real errors or setup issues and how you solved them._
- What you would improve with more time: _Describe a specific next improvement._

## Evidence to insert

Add screenshots showing the student's PDB name for calendar tests, each denied result with its corresponding audit row, access-control failure, injection rejection, and the two TKPROF summaries.

