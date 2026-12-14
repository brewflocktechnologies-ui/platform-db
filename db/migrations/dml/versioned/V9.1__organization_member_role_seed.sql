-- DML V9.1: ordinary organization members, and what an organization administrator does in its workspaces
-- Requires: the DDL stream
-- Source: PRODUCTOPS-12

INSERT INTO platform.role(code, scope, description)
VALUES ('ORG_MEMBER', 'ORGANIZATION', 'Organization member')
ON CONFLICT (code) DO NOTHING;

INSERT INTO platform.role_permission(role_code, permission_code)
VALUES
  ('ORG_MEMBER', 'organization.read'),
  ('ORG_ADMIN', 'workspace.read'),
  ('ORG_ADMIN', 'workspace.manage'),
  ('ORG_ADMIN', 'workspace.member.manage')
ON CONFLICT DO NOTHING;
