# Tests

| Test | Script | Expected outcome |
|---|---|---|
| PK, FK, unique, not-null, check constraints | `database/tests/08_constraint_tests.sql` | Each invalid row is rejected and the error is displayed; the fixture rolls back. |
| CASCADE, SET NULL, NO ACTION | `database/tests/09_cascade_tests.sql` | A payment cascades with its session; the attendant key becomes null; deleting a referenced vehicle is rejected. |
| Orphans, constraint state, row counts | `database/tests/10_validation.sql` | Zero orphan counts; constraints enabled and validated; row counts reconciled. |
| Date and fee functions | `tests/01_function_tests.sql` | Weekday, weekend and holiday values; fee and free-space results match the boundary rules. |
| Business procedures and rollback | `tests/02_business_tests.sql` | Entry and exit commit and roll back correctly; the script creates and removes its own fixtures. |
| Denied and allowed DML, audit | `tests/03_phase6_policy_tests.sql` | The calendar date decides the outcome; `AUDIT_LOG` shows user, table, operation and result. |
| Access control and injection | `tests/04_security_tests.sql` | Direct DML by an unauthorized user fails; input is treated as data. |