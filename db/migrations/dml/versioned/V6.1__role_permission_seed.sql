-- DML V6.1: platform.role_permission reference data
-- Requires: the DDL stream
-- Source: PRODUCTOPS-9

INSERT INTO platform.role_permission(role_code, permission_code)
SELECT 'TENANT_OWNER', code FROM platform.permission
ON CONFLICT DO NOTHING;

INSERT INTO platform.role_permission(role_code, permission_code)
SELECT 'TENANT_ADMIN', code FROM platform.permission WHERE code <> 'tenant.manage'
ON CONFLICT DO NOTHING;

INSERT INTO platform.role_permission(role_code, permission_code)
VALUES
  ('ORG_ADMIN', 'organization.read'),
  ('ORG_ADMIN', 'organization.manage'),
  ('WORKSPACE_ADMIN', 'workspace.read'),
  ('WORKSPACE_ADMIN', 'workspace.manage'),
  ('WORKSPACE_ADMIN', 'workspace.member.manage'),
  ('WORKSPACE_MEMBER', 'workspace.read')
ON CONFLICT DO NOTHING;
