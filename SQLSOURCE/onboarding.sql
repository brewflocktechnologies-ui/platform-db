-- Test tenant only. Uses the real (singular) table names.
BEGIN;

-- 1. tenant
INSERT INTO platform.tenant (id, tenant_key, name)
VALUES ('11111111-1111-1111-1111-111111111111', 'sql-test-tenant', 'SQL Test Tenant');

INSERT INTO platform.tenant_settings (tenant_id) VALUES ('11111111-1111-1111-1111-111111111111');

INSERT INTO platform.subscription (tenant_id, product_id, plan_id)
SELECT '11111111-1111-1111-1111-111111111111', p.product_id, p.id
FROM platform.plan p
JOIN platform.product pr ON pr.id = p.product_id
WHERE pr.code = 'SUPPORT' AND p.code = 'STARTER';

-- 2. organization and workspace
INSERT INTO platform.organization (id, tenant_id, name)
VALUES ('22222222-2222-2222-2222-222222222222', '11111111-1111-1111-1111-111111111111', 'SQL Test Organization');

INSERT INTO platform.workspace (id, tenant_id, organization_id, name)
VALUES ('33333333-3333-3333-3333-333333333333', '11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222', 'SQL Test Workspace');

-- 3. user (this user cannot log in)
INSERT INTO platform.platform_user (id) VALUES ('44444444-4444-4444-4444-444444444444');

INSERT INTO platform.external_identity (user_id, issuer, subject)
VALUES ('44444444-4444-4444-4444-444444444444', 'sql-test-issuer', 'sql-test-subject');

-- 4. memberships
INSERT INTO platform.tenant_membership (tenant_id, user_id, role_code, role_scope)
VALUES ('11111111-1111-1111-1111-111111111111', '44444444-4444-4444-4444-444444444444', 'TENANT_OWNER', 'TENANT');

INSERT INTO platform.organization_membership (tenant_id, organization_id, user_id, role_code, role_scope)
VALUES ('11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222', '44444444-4444-4444-4444-444444444444', 'ORG_ADMIN', 'ORGANIZATION');

INSERT INTO platform.workspace_membership (tenant_id, workspace_id, user_id, role_code, role_scope)
VALUES ('11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333333', '44444444-4444-4444-4444-444444444444', 'WORKSPACE_ADMIN', 'WORKSPACE');

-- 5. channel and agent
INSERT INTO platform.chat_inbox (id, tenant_id, workspace_id, code, name)
VALUES ('55555555-5555-5555-5555-555555555555', '11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333333', 'sql-test-web', 'SQL Test Inbox');

INSERT INTO platform.chat_widget_site (tenant_id, workspace_id, inbox_id, name, public_key)
VALUES ('11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333333', '55555555-5555-5555-5555-555555555555', 'SQL Test Site', 'sql-test-' || gen_random_uuid());

INSERT INTO platform.chat_agent (tenant_id, user_id) VALUES ('11111111-1111-1111-1111-111111111111', '44444444-4444-4444-4444-444444444444');

INSERT INTO platform.chat_agent_inbox (tenant_id, workspace_id, inbox_id, user_id)
VALUES ('11111111-1111-1111-1111-111111111111', '33333333-3333-3333-3333-333333333333', '55555555-5555-5555-5555-555555555555', '44444444-4444-4444-4444-444444444444');

ROLLBACK;  -- change to COMMIT only after approval