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
    -- Every policy restricts to the tenant of the transaction, except these: three restrict to its user, and
    -- unscoped_read (checked below) lets a worker find the tenants with due chat work (adr-002), and
    -- platform_admin_read (checked below) lets a verified platform administrator read the tenant registry
    IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'platform'
                 AND policyname NOT IN ('member_read', 'own_memberships', 'own_requests', 'unscoped_read', 'platform_admin_read', 'public_lookup')
                 AND (qual IS NULL OR with_check IS NULL
                      OR qual NOT LIKE '%app.tenant_id%' OR with_check NOT LIKE '%app.tenant_id%')) THEN
        RAISE EXCEPTION 'a policy does not restrict both reads and writes to app.tenant_id';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'platform'
                 AND ((policyname IN ('member_read', 'own_memberships') AND (cmd <> 'SELECT' OR qual NOT LIKE '%app.user_id%'))
                      OR (policyname = 'own_requests' AND (qual NOT LIKE '%app.user_id%' OR with_check NOT LIKE '%app.user_id%')))) THEN
        RAISE EXCEPTION 'a user-scoped policy writes, or does not restrict to app.user_id';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'platform' AND policyname = 'unscoped_read'
                 AND (tablename <> 'chat_pending_work' OR cmd <> 'SELECT'
                      OR qual <> '(NULLIF(current_setting(''app.tenant_id''::text, true), ''''::text) IS NULL)')) THEN
        RAISE EXCEPTION 'unscoped_read is not a read of chat_pending_work limited to sessions without a tenant';
    END IF;
    -- public_lookup (design studio): public routes carry no tenant yet; they may read only the ids of published systems
    IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'platform' AND policyname = 'public_lookup'
                 AND (tablename <> 'design_system_directory' OR cmd <> 'SELECT'
                      OR qual <> '((NULLIF(current_setting(''app.tenant_id''::text, true), ''''::text) IS NULL) AND published)')) THEN
        RAISE EXCEPTION 'public_lookup is not a read of the published design_system_directory rows, limited to sessions without a tenant';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'platform' AND policyname = 'platform_admin_read'
                 AND (tablename NOT IN ('tenant', 'tenant_membership', 'subscription', 'tenant_audit_event') OR cmd <> 'SELECT'
                      OR qual NOT LIKE '%app.platform_admin%' OR qual NOT LIKE '%app.tenant_id%' OR with_check IS NOT NULL)) THEN
        RAISE EXCEPTION 'platform_admin_read is not a read-only policy on the registry tables, tied to app.platform_admin';
    END IF;
    IF (SELECT count(*) FROM pg_policies WHERE schemaname = 'platform' AND policyname = 'platform_admin_read') <> 4 THEN
        RAISE EXCEPTION 'platform_admin_read must exist on exactly tenant, tenant_membership, subscription and tenant_audit_event';
    END IF;
    -- What a session without a tenant can read must stay ids and times
    IF (SELECT array_agg(column_name::text ORDER BY column_name::text) FROM information_schema.columns
        WHERE table_schema = 'platform' AND table_name = 'chat_pending_work')
       IS DISTINCT FROM ARRAY['due_at', 'kind', 'tenant_id'] THEN
        RAISE EXCEPTION 'chat_pending_work holds more than tenant_id, kind and due_at';
    END IF;
    IF NOT (SELECT relrowsecurity AND relforcerowsecurity FROM pg_class WHERE oid = 'platform.tenant'::regclass) THEN
        RAISE EXCEPTION 'platform.tenant lacks forced row-level security';
    END IF;
    IF EXISTS (SELECT 1 FROM unnest(ARRAY['product', 'plan', 'capability', 'plan_capability', 'permission', 'role', 'role_permission']) AS t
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
INSERT INTO platform.platform_user (id) VALUES ('10000000-0000-4000-8000-ffffffffff01');
INSERT INTO platform.tenant_membership (tenant_id, user_id, role_code) VALUES
    ('00000000-0000-4000-8000-ffffffffff0a', '10000000-0000-4000-8000-ffffffffff01', 'TENANT_OWNER'),
    ('00000000-0000-4000-8000-ffffffffff0b', '10000000-0000-4000-8000-ffffffffff01', 'TENANT_OWNER');
INSERT INTO platform.platform_user (id) VALUES ('10000000-0000-4000-8000-ffffffffff02');
INSERT INTO platform.idempotency_request (user_id, idempotency_key, request_hash, resource_id) VALUES
    ('10000000-0000-4000-8000-ffffffffff02', 'rls-test-key', 'x', '00000000-0000-4000-8000-ffffffffff0a');
INSERT INTO platform.organization (id, tenant_id, name) VALUES
    ('20000000-0000-4000-8000-ffffffffff0a', '00000000-0000-4000-8000-ffffffffff0a', 'A org'),
    ('20000000-0000-4000-8000-ffffffffff0b', '00000000-0000-4000-8000-ffffffffff0b', 'B org');

INSERT INTO platform.workspace (id, tenant_id, organization_id, name) VALUES
    ('30000000-0000-4000-8000-ffffffffff0b', '00000000-0000-4000-8000-ffffffffff0b', '20000000-0000-4000-8000-ffffffffff0b', 'B ws');

SET LOCAL ROLE platform_app;

DO $$
DECLARE
    a constant uuid := '00000000-0000-4000-8000-ffffffffff0a';
    b constant uuid := '00000000-0000-4000-8000-ffffffffff0b';
BEGIN
    IF (SELECT count(*) FROM platform.organization) <> 0 THEN
        RAISE EXCEPTION 'rows visible without a tenant';
    END IF;

    IF (SELECT count(*) FROM platform.tenant) <> 0 THEN
        RAISE EXCEPTION 'tenants visible without a tenant or a user';
    END IF;

    -- A user alone sees exactly their own tenants and memberships, and can change nothing
    PERFORM set_config('app.user_id', '10000000-0000-4000-8000-ffffffffff01', true);
    IF (SELECT array_agg(id ORDER BY id) FROM platform.tenant) IS DISTINCT FROM ARRAY[a, b]
       OR (SELECT array_agg(tenant_id ORDER BY tenant_id) FROM platform.tenant_membership) IS DISTINCT FROM ARRAY[a, b] THEN
        RAISE EXCEPTION 'a user does not see exactly their own tenants and memberships';
    END IF;
    IF (SELECT count(*) FROM platform.idempotency_request) <> 0 THEN
        RAISE EXCEPTION 'another user''s idempotency keys are visible';
    END IF;
    UPDATE platform.tenant_membership SET status = 'REVOKED';
    IF FOUND THEN
        RAISE EXCEPTION 'a membership was written without a tenant';
    END IF;
    UPDATE platform.tenant SET name = 'x';
    IF FOUND THEN
        RAISE EXCEPTION 'a tenant was written without a tenant';
    END IF;
    -- With a tenant selected the user must add nothing: B stays out although the user belongs to it
    PERFORM set_config('app.tenant_id', a::text, true);
    IF (SELECT array_agg(id) FROM platform.tenant) IS DISTINCT FROM ARRAY[a]
       OR EXISTS (SELECT 1 FROM platform.tenant_membership WHERE tenant_id <> a) THEN
        RAISE EXCEPTION 'tenant A does not see exactly its own tenant and memberships';
    END IF;
    PERFORM set_config('app.user_id', '', true);
    BEGIN
        INSERT INTO platform.tenant (tenant_key, name) VALUES ('rls-test-c', 'C');
        RAISE EXCEPTION 'a tenant row was written for another tenant id';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        UPDATE platform.tenant_membership SET role_code = 'WORKSPACE_MEMBER';
        RAISE EXCEPTION 'a workspace role was accepted as a tenant role';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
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
    -- Workspaces and their memberships stay within one tenant and one level of role
    BEGIN
        INSERT INTO platform.workspace_membership (tenant_id, workspace_id, user_id, role_code)
        VALUES (a, '30000000-0000-4000-8000-ffffffffff0b', '10000000-0000-4000-8000-ffffffffff01', 'WORKSPACE_MEMBER');
        RAISE EXCEPTION 'tenant A added a member to a tenant B workspace';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO platform.organization_membership (tenant_id, organization_id, user_id, role_code)
        VALUES (a, '20000000-0000-4000-8000-ffffffffff0a', '10000000-0000-4000-8000-ffffffffff01', 'WORKSPACE_MEMBER');
        RAISE EXCEPTION 'a workspace role was accepted as an organization role';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    IF (SELECT count(*) FROM platform.workspace) <> 0 THEN
        RAISE EXCEPTION 'tenant A sees a tenant B workspace';
    END IF;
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

-- The registry: a platform administrator reads every tenant, and only reads
DO $$
DECLARE
    a constant uuid := '00000000-0000-4000-8000-ffffffffff0a';
    b constant uuid := '00000000-0000-4000-8000-ffffffffff0b';
BEGIN
    PERFORM set_config('app.tenant_id', '', true);
    PERFORM set_config('app.user_id', '', true);
    PERFORM set_config('app.platform_admin', 'off', true);
    IF (SELECT count(*) FROM platform.tenant) <> 0 OR (SELECT count(*) FROM platform.tenant_membership) <> 0 THEN
        RAISE EXCEPTION 'tenants are visible without the platform-admin setting';
    END IF;
    PERFORM set_config('app.platform_admin', 'on', true);
    IF (SELECT array_agg(id ORDER BY id) FROM platform.tenant WHERE id IN (a, b)) IS DISTINCT FROM ARRAY[a, b]
       OR (SELECT count(*) FROM platform.tenant_membership WHERE tenant_id IN (a, b)) <> 2 THEN
        RAISE EXCEPTION 'a platform administrator does not see every tenant and its memberships';
    END IF;
    UPDATE platform.tenant SET name = 'x';
    IF FOUND THEN
        RAISE EXCEPTION 'a tenant was written through the platform-admin read policy';
    END IF;
    UPDATE platform.tenant_membership SET status = 'REVOKED';
    IF FOUND THEN
        RAISE EXCEPTION 'a membership was written through the platform-admin read policy';
    END IF;
    -- The setting never widens a selected tenant
    PERFORM set_config('app.tenant_id', a::text, true);
    IF (SELECT array_agg(id) FROM platform.tenant) IS DISTINCT FROM ARRAY[a] THEN
        RAISE EXCEPTION 'the platform-admin setting widened a selected tenant';
    END IF;
END
$$;

ROLLBACK;
\echo row-level security and privilege checks passed
