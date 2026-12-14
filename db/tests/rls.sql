-- Isolation and least-privilege checks. Run as the database admin AFTER the migrations and roles.sql:
--   psql -v ON_ERROR_STOP=1 -f db/tests/rls.sql
-- Raises on the first failure and rolls everything back, so it leaves no rows.
\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns col
               JOIN pg_class c ON c.relname = col.table_name AND c.relnamespace = 'platform'::regnamespace
               WHERE col.table_schema = 'platform' AND col.column_name = 'tenant_id'
                 AND NOT (c.relrowsecurity AND c.relforcerowsecurity)) THEN
        RAISE EXCEPTION 'a table with tenant_id lacks forced row-level security';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'platform'
                 AND (qual IS NULL OR with_check IS NULL
                      OR qual NOT LIKE '%app.tenant_id%' OR with_check NOT LIKE '%app.tenant_id%')) THEN
        RAISE EXCEPTION 'a policy does not restrict both reads and writes to app.tenant_id';
    END IF;
    IF EXISTS (SELECT 1 FROM unnest(ARRAY['tenant', 'product', 'plan', 'capability', 'plan_capability', 'permission', 'role', 'role_permission']) AS t
               WHERE has_table_privilege('platform_app', 'platform.' || t, 'INSERT, UPDATE'))
       OR has_table_privilege('platform_app', 'platform.tenant_audit_event', 'UPDATE') THEN
        RAISE EXCEPTION 'the application role may write a read-only table or change an audit event';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname IN ('platform_app', 'platform_app_rw')
                 AND (rolsuper OR rolbypassrls OR rolcreaterole OR rolcreatedb)) THEN
        RAISE EXCEPTION 'the application role has an administrative attribute';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_class WHERE relnamespace = 'platform'::regnamespace AND relkind = 'r'
                 AND (pg_has_role('platform_app', relowner, 'MEMBER') OR has_table_privilege('platform_app', oid, 'DELETE, TRUNCATE'))) THEN
        RAISE EXCEPTION 'the application role owns a table or may delete from one';
    END IF;
END
$$;

INSERT INTO platform.tenant (id, tenant_key, name) VALUES
    ('00000000-0000-4000-8000-ffffffffff0a', 'rls-test-a', 'A'),
    ('00000000-0000-4000-8000-ffffffffff0b', 'rls-test-b', 'B');
INSERT INTO platform.organization (id, tenant_id, name) VALUES
    ('20000000-0000-4000-8000-ffffffffff0a', '00000000-0000-4000-8000-ffffffffff0a', 'A org'),
    ('20000000-0000-4000-8000-ffffffffff0b', '00000000-0000-4000-8000-ffffffffff0b', 'B org');

SET LOCAL ROLE platform_app;

DO $$
DECLARE
    a constant uuid := '00000000-0000-4000-8000-ffffffffff0a';
    b constant uuid := '00000000-0000-4000-8000-ffffffffff0b';
BEGIN
    IF (SELECT count(*) FROM platform.organization) <> 0 THEN
        RAISE EXCEPTION 'rows visible without a tenant';
    END IF;

    PERFORM set_config('app.tenant_id', a::text, true);
    IF (SELECT array_agg(tenant_id) FROM platform.organization) IS DISTINCT FROM ARRAY[a] THEN
        RAISE EXCEPTION 'tenant A does not see exactly its own rows';
    END IF;

    -- Own rows can be written, so the refusals below come from row-level security, not from a missing grant
    INSERT INTO platform.organization (tenant_id, name) VALUES (a, 'A second');
    UPDATE platform.organization SET name = 'A renamed' WHERE name = 'A second';

    BEGIN
        INSERT INTO platform.organization (tenant_id, name) VALUES (b, 'x');
        RAISE EXCEPTION 'tenant A wrote a row for tenant B';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        UPDATE platform.organization SET tenant_id = b;
        RAISE EXCEPTION 'tenant A moved a row to tenant B';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        INSERT INTO platform.workspace (tenant_id, organization_id, name)
        VALUES (a, '20000000-0000-4000-8000-ffffffffff0b', 'x');
        RAISE EXCEPTION 'tenant A referenced a tenant B organization';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        CREATE TABLE platform.rls_test (i int);
        RAISE EXCEPTION 'the application role can create tables';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        ALTER TABLE platform.organization DISABLE ROW LEVEL SECURITY;
        RAISE EXCEPTION 'the application role can disable row-level security';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
END
$$;

ROLLBACK;
\echo row-level security and privilege checks passed
