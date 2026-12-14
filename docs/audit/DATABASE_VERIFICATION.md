# Database verification (PRODUCTOPS-13), 2026-12-15

Fresh PostgreSQL 18.7 with the migrator image. No migration was added or changed by this work.

| Check | Result |
|---|---|
| 68 DDL and 9 DML migrations on an empty database; verify; second run applies nothing | PASS |
| `roles.sql` twice; seed scripts twice | PASS |
| 21 tables, all with primary keys; 10 `tenant_id` tables with forced RLS | PASS |
| Reference data | 1 product, 3 plans, 5 capabilities, 7 roles, 8 permissions, 26 role permissions, 3 plan capabilities |
| Duplicate keys, identities and memberships; invalid and cross-tenant references; wrong-level role | PASS, rejected |
| No superuser or BYPASSRLS, owns no table, no DELETE, no access to Flyway history | PASS |
| `stage` environment accepted; wrong directory refused | PASS |
| Foreign keys without a leading index | 14 (open, Low) |

`vendor-databases.sql` now creates only Keycloak's database (PASS, re-run against the local server). Existing `openfga` databases are not touched.
