-- DML V12.1: chat permissions
-- Requires: the DDL stream
-- Source: PRODUCTOPS-17

INSERT INTO platform.permission(code, description)
VALUES
  ('chat.configure', 'Configure chat inboxes, widget sites and agents'),
  ('chat.agent', 'Handle chat conversations'),
  ('chat.supervise', 'Supervise chat conversations')
ON CONFLICT (code) DO NOTHING;

INSERT INTO platform.role_permission(role_code, permission_code)
VALUES
  ('TENANT_OWNER', 'chat.configure'),
  ('TENANT_ADMIN', 'chat.configure'),
  ('WORKSPACE_ADMIN', 'chat.configure'),
  ('WORKSPACE_ADMIN', 'chat.agent'),
  ('WORKSPACE_MEMBER', 'chat.agent'),
  ('WORKSPACE_ADMIN', 'chat.supervise')
ON CONFLICT DO NOTHING;
