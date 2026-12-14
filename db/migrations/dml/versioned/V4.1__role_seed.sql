-- DML V4.1: platform.role reference data
-- Requires: the DDL stream
-- Source: PRODUCTOPS-9

INSERT INTO platform.role(code, scope, description)
VALUES
  ('TENANT_OWNER', 'TENANT', 'Tenant owner'),
  ('TENANT_ADMIN', 'TENANT', 'Tenant administrator'),
  ('ORG_ADMIN', 'ORGANIZATION', 'Organization administrator'),
  ('WORKSPACE_ADMIN', 'WORKSPACE', 'Workspace administrator'),
  ('WORKSPACE_MEMBER', 'WORKSPACE', 'Workspace member')
ON CONFLICT (code) DO NOTHING;
