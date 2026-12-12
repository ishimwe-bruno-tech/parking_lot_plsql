# Test execution record

These are test scripts, not evidence that the tests have been run. Capture the actual output with the PDB name visible and retain screenshots in `screenshots/`.

| Test | Script | Expected outcome | Actual result / evidence |
|---|---|---|---|
| PK, FK, unique, not-null, check constraints | `database/tests/08_constraint_tests.sql` | Each invalid row is rejected and error is displayed; fixture rolls back. | _Run in the PDB_ |
| CASCADE, SET NULL, NO ACTION | `database/tests/09_cascade_tests.sql` | Payment cascades with its session; attendant FK becomes null; referenced vehicle deletion is rejected. | _Run before policy triggers or on a test environment/date where permitted_ |
| No orphans / valid constraints / row counts | `database/tests/10_validation.sql` | Zero orphan counts; enabled/validated constraints; source and target counts reconciled. | _Run after loading verified source_ |
| Date and fee functions | `tests/01_function_tests.sql` | Weekday/weekend and configured holiday calendar values; fee and spaces results match boundary rules. | _Run in the PDB_ |
| Business procedures / transaction rollback | `tests/02_business_tests.sql` | Entry/exit commit and rollback behavior is verified against fixtures. | _Run in the PDB_ |
| Phase VI denied/allowed DML and audit | `tests/03_phase6_policy_tests.sql` | Matching calendar date determines outcome; `AUDIT_LOG` shows user, table, operation, result. | _Run on appropriate dates in the PDB_ |
| Access control and injection | `tests/04_security_tests.sql` | Unauthorized direct DML fails; input is treated as data and cannot change query structure. | _Run as separate clerk and manager users_ |

