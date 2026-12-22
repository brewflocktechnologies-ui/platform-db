-- Test tenant only. Uses the real (singular) table names.
BEGIN;

-- reverse order: children first, tenant last
DELETE FROM platform.chat_agent_inbox WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.chat_agent WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.chat_widget_site WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.chat_inbox WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.workspace_membership WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.organization_membership WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.tenant_membership WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.workspace WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.organization WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.subscription WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.tenant_settings WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.tenant_capability_override WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.tenant_audit_event WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.tenant_outbox WHERE tenant_id = '11111111-1111-1111-1111-111111111111';
DELETE FROM platform.tenant WHERE id = '11111111-1111-1111-1111-111111111111';

-- the test user, only if no other tenant uses it
DELETE FROM platform.external_identity WHERE user_id = '44444444-4444-4444-4444-444444444444'
  AND NOT EXISTS (SELECT 1 FROM platform.tenant_membership WHERE user_id = '44444444-4444-4444-4444-444444444444');
DELETE FROM platform.platform_user WHERE id = '44444444-4444-4444-4444-444444444444'
  AND NOT EXISTS (SELECT 1 FROM platform.tenant_membership WHERE user_id = '44444444-4444-4444-4444-444444444444');

ROLLBACK;  -- change to COMMIT only after approval