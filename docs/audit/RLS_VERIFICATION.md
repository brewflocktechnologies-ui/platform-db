# Row-level security verification (PRODUCTOPS-13), 2026-12-15

As `platform_app`, logged in with its own password.

| ID | Case | Result |
|---|---|---|
| RLS-001 | No tenant context | PASS, 0 rows (tenant registry included) |
| RLS-002 | Tenant A reads its own | PASS |
| RLS-003 | Tenant A reads B | PASS, 0 rows |
| RLS-004 | Tenant A writes or moves a row to B | PASS, rejected |
| RLS-005 | Cross-tenant reference | PASS, rejected |
| RLS-006 | Same session, then tenant B | PASS, no leakage; also `PoolIsolationIT` on a one-connection pool |
| RLS-007 | DDL | PASS, denied |
| RLS-008 | Disable RLS, become another role | PASS, denied |

`db/tests/rls.sql` passes and fails when FORCE is removed. The two policies without `WITH CHECK` are the read-only, user-scoped `member_read` and `own_memberships`.
