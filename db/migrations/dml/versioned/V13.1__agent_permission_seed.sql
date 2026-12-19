-- DML V13.1: AI agent permissions
-- Requires: the DDL stream
-- Source: platform-aiagent, Phase 1 (docs/adr/0014 there)

INSERT INTO platform.permission(code, description)
VALUES
  ('agent.use', 'Talk to the AI agent; own conversations and memory'),
  ('agent.approve', 'Decide actions of the AI agent that wait for staff approval'),
  ('agent.admin', 'AI agent configuration views, cost reports and memory removal')
ON CONFLICT (code) DO NOTHING;

-- Tenant roles only: agent.enter_tenant reads the role of the tenant membership
INSERT INTO platform.role_permission(role_code, permission_code)
VALUES
  ('TENANT_OWNER', 'agent.use'),
  ('TENANT_OWNER', 'agent.approve'),
  ('TENANT_OWNER', 'agent.admin'),
  ('TENANT_ADMIN', 'agent.use'),
  ('TENANT_ADMIN', 'agent.approve'),
  ('TENANT_ADMIN', 'agent.admin'),
  ('TENANT_MEMBER', 'agent.use')
ON CONFLICT DO NOTHING;
