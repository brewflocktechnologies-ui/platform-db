-- The AI agent's schema as its own role: tenant isolation, agent.enter_tenant and the limits of agent_app.
-- Run as the database admin AFTER the migrations and roles.sql with -v agent_password=...:
--   psql -v ON_ERROR_STOP=1 -f db/tests/agent_rls.sql
-- Raises on the first failure and rolls everything back, so it leaves no rows.
\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_class c WHERE c.relnamespace IN ('agent'::regnamespace, 'agent_checkpoint'::regnamespace) AND c.relkind = 'r'
                 AND NOT (c.relrowsecurity AND c.relforcerowsecurity)) THEN
        RAISE EXCEPTION 'a table of schema agent or agent_checkpoint lacks forced row-level security';
    END IF;
    -- The one exception is the read-only policy that lets background work find due rows of pending_work
    IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname IN ('agent', 'agent_checkpoint')
                 AND NOT (tablename = 'pending_work' AND policyname = 'unscoped_read' AND cmd = 'SELECT')
                 AND (qual IS NULL OR with_check IS NULL
                      OR qual NOT LIKE '%app.tenant_id%' OR with_check NOT LIKE '%app.tenant_id%')) THEN
        RAISE EXCEPTION 'a policy of schema agent does not restrict both reads and writes to app.tenant_id';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname IN ('agent_app', 'agent_app_rw')
                 AND (rolsuper OR rolbypassrls OR rolcreaterole OR rolcreatedb)) THEN
        RAISE EXCEPTION 'the agent role has an administrative attribute';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_class WHERE relnamespace IN ('agent'::regnamespace, 'platform'::regnamespace)
                 AND relkind = 'r' AND pg_has_role('agent_app', relowner, 'MEMBER')) THEN
        RAISE EXCEPTION 'the agent role owns a table';
    END IF;
    IF has_schema_privilege('agent_app', 'platform', 'USAGE') OR has_schema_privilege('agent_app', 'agent', 'CREATE') THEN
        RAISE EXCEPTION 'the agent role can use schema platform or create in schema agent';
    END IF;
    IF has_schema_privilege('platform_app', 'agent', 'USAGE')
       OR has_function_privilege('platform_app', 'agent.enter_tenant(text, text, uuid)', 'EXECUTE') THEN
        RAISE EXCEPTION 'platform_app can reach schema agent';
    END IF;
    -- What was recorded stays as it was recorded
    IF has_table_privilege('agent_app', 'agent.audit_event', 'UPDATE, DELETE, TRUNCATE')
       OR has_table_privilege('agent_app', 'agent.tool_execution', 'UPDATE, DELETE, TRUNCATE') THEN
        RAISE EXCEPTION 'the agent role can rewrite its own records';
    END IF;
    -- A published definition stays as a run was answered with it; an agent is archived, never removed
    IF has_table_privilege('agent_app', 'agent.agent_version', 'UPDATE, DELETE, TRUNCATE')
       OR has_table_privilege('agent_app', 'agent.agent', 'DELETE, TRUNCATE')
       OR has_table_privilege('agent_app', 'agent.agent_alias', 'DELETE, TRUNCATE') THEN
        RAISE EXCEPTION 'the agent role can rewrite a published agent definition or remove an agent';
    END IF;
END
$$;

INSERT INTO platform.tenant (id, tenant_key, name, status) VALUES
    ('00000000-0000-4000-8000-ffffffffff0a', 'rls-test-a', 'A', 'ACTIVE'),
    ('00000000-0000-4000-8000-ffffffffff0b', 'rls-test-b', 'B', 'ACTIVE'),
    ('00000000-0000-4000-8000-ffffffffff0c', 'rls-test-c', 'C', 'SUSPENDED');
INSERT INTO platform.platform_user (id) VALUES
    ('10000000-0000-4000-8000-ffffffffff01'), ('10000000-0000-4000-8000-ffffffffff02');
INSERT INTO platform.external_identity (user_id, issuer, subject) VALUES
    ('10000000-0000-4000-8000-ffffffffff01', 'iss', 'member-of-a'),
    ('10000000-0000-4000-8000-ffffffffff02', 'iss', 'revoked-in-a');
INSERT INTO platform.tenant_membership (tenant_id, user_id, role_code, status) VALUES
    ('00000000-0000-4000-8000-ffffffffff0a', '10000000-0000-4000-8000-ffffffffff01', 'TENANT_MEMBER', 'ACTIVE'),
    ('00000000-0000-4000-8000-ffffffffff0c', '10000000-0000-4000-8000-ffffffffff01', 'TENANT_OWNER', 'ACTIVE'),
    ('00000000-0000-4000-8000-ffffffffff0a', '10000000-0000-4000-8000-ffffffffff02', 'TENANT_OWNER', 'REVOKED');
INSERT INTO agent.conversation (id, tenant_id, user_id) VALUES
    ('40000000-0000-4000-8000-ffffffffff0b', '00000000-0000-4000-8000-ffffffffff0b', '10000000-0000-4000-8000-ffffffffff01');
INSERT INTO agent.model_credential (tenant_id, provider, key_hint, created_by) VALUES
    ('00000000-0000-4000-8000-ffffffffff0b', 'anthropic', 'aaaa', 'test');
INSERT INTO agent.agent (id, tenant_id, slug, name) VALUES
    ('50000000-0000-4000-8000-ffffffffff0b', '00000000-0000-4000-8000-ffffffffff0b', 'support', 'Support');
INSERT INTO agent.agent_version (id, tenant_id, agent_id, version, definition, digest, created_by) VALUES
    ('60000000-0000-4000-8000-ffffffffff0b', '00000000-0000-4000-8000-ffffffffff0b',
     '50000000-0000-4000-8000-ffffffffff0b', 1, '{}', repeat('0', 64), 'test');

SET LOCAL ROLE agent_app;

DO $$
DECLARE
    a constant uuid := '00000000-0000-4000-8000-ffffffffff0a';
    b constant uuid := '00000000-0000-4000-8000-ffffffffff0b';
    c constant uuid := '00000000-0000-4000-8000-ffffffffff0c';
    u constant uuid := '10000000-0000-4000-8000-ffffffffff01';
    got record;
BEGIN
    IF (SELECT count(*) FROM agent.conversation) <> 0 THEN
        RAISE EXCEPTION 'conversations visible without a tenant';
    END IF;
    BEGIN
        PERFORM 1 FROM platform.tenant_membership;
        RAISE EXCEPTION 'the agent role reads a platform table';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;

    -- Not a member, a revoked member, a suspended tenant, an unknown subject: no row, no tenant set
    IF EXISTS (SELECT 1 FROM agent.enter_tenant('iss', 'member-of-a', b))
       OR EXISTS (SELECT 1 FROM agent.enter_tenant('iss', 'revoked-in-a', a))
       OR EXISTS (SELECT 1 FROM agent.enter_tenant('iss', 'member-of-a', c))
       OR EXISTS (SELECT 1 FROM agent.enter_tenant('other', 'member-of-a', a))
       OR EXISTS (SELECT 1 FROM agent.enter_tenant('iss', 'nobody', a)) THEN
        RAISE EXCEPTION 'enter_tenant let someone in who is not an active member of an active tenant';
    END IF;
    IF current_setting('app.tenant_id', true) <> '' OR (SELECT count(*) FROM agent.conversation) <> 0 THEN
        RAISE EXCEPTION 'a refused enter_tenant left a tenant set';
    END IF;

    -- A member: the user, the permissions of the tenant role, and the tenant set
    SELECT * INTO got FROM agent.enter_tenant('iss', 'member-of-a', a);
    IF got.user_id IS DISTINCT FROM u OR NOT ('agent.use' = ANY (got.permissions))
       OR 'agent.admin' = ANY (got.permissions) OR current_setting('app.tenant_id', true) <> a::text THEN
        RAISE EXCEPTION 'enter_tenant did not answer the member, the role''s permissions and set the tenant';
    END IF;

    INSERT INTO agent.conversation (tenant_id, user_id, title) VALUES (a, u, 'mine');
    IF (SELECT array_agg(tenant_id) FROM agent.conversation) IS DISTINCT FROM ARRAY[a] THEN
        RAISE EXCEPTION 'tenant A does not see exactly its own conversations';
    END IF;
    BEGIN
        INSERT INTO agent.conversation (tenant_id, user_id) VALUES (b, u);
        RAISE EXCEPTION 'tenant A wrote a conversation for tenant B';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        UPDATE agent.conversation SET tenant_id = b;
        RAISE EXCEPTION 'tenant A moved a conversation to tenant B';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    DELETE FROM agent.conversation WHERE tenant_id = b;
    IF FOUND THEN
        RAISE EXCEPTION 'tenant A deleted a conversation of tenant B';
    END IF;
    -- A tenant's own provider key: that B has one is B's to know
    IF (SELECT count(*) FROM agent.model_credential) <> 0 THEN
        RAISE EXCEPTION 'tenant A sees that tenant B has a provider key';
    END IF;
    INSERT INTO agent.model_credential (tenant_id, provider, key_hint, created_by) VALUES (a, 'anthropic', 'bbbb', 'test');
    BEGIN
        INSERT INTO agent.model_credential (tenant_id, provider, key_hint, created_by) VALUES (b, 'gemini', 'cccc', 'test');
        RAISE EXCEPTION 'tenant A recorded a provider key for tenant B';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    -- The registry: tenant A sees its own agent, cannot name B's version, and cannot write one for B
    IF (SELECT count(*) FROM agent.agent) <> 0 OR (SELECT count(*) FROM agent.agent_version) <> 0 THEN
        RAISE EXCEPTION 'tenant A sees an agent of tenant B';
    END IF;
    INSERT INTO agent.agent (id, tenant_id, slug, name)
        VALUES ('50000000-0000-4000-8000-ffffffffff0a', a, 'support', 'Support');
    INSERT INTO agent.agent_version (id, tenant_id, agent_id, version, definition, digest, created_by)
        VALUES ('60000000-0000-4000-8000-ffffffffff0a', a, '50000000-0000-4000-8000-ffffffffff0a', 1, '{}',
                repeat('0', 64), 'test');
    INSERT INTO agent.agent_alias (tenant_id, agent_id, alias, version_id, updated_by)
        VALUES (a, '50000000-0000-4000-8000-ffffffffff0a', 'production', '60000000-0000-4000-8000-ffffffffff0a', 'test');
    BEGIN
        INSERT INTO agent.agent (tenant_id, slug, name) VALUES (b, 'support', 'Support');
        RAISE EXCEPTION 'tenant A wrote an agent for tenant B';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        -- The version of tenant B's agent, as an alias of tenant A's agent
        UPDATE agent.agent_alias SET version_id = '60000000-0000-4000-8000-ffffffffff0b';
        RAISE EXCEPTION 'tenant A pointed an alias at a version of tenant B';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        UPDATE agent.conversation SET agent_id = '50000000-0000-4000-8000-ffffffffff0b';
        RAISE EXCEPTION 'tenant A gave its conversation to an agent of tenant B';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        UPDATE agent.agent_version SET definition = '{"changed": true}';
        RAISE EXCEPTION 'the agent role changed a published definition';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    BEGIN
        CREATE TABLE agent.rls_test (i int);
        RAISE EXCEPTION 'the agent role can create tables';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
END
$$;

ROLLBACK;
\echo agent schema isolation and privilege checks passed
