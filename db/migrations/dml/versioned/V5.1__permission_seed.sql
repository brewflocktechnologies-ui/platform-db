-- DML V5.1: platform.permission reference data
-- Requires: the DDL stream
-- Source: PRODUCTOPS-9

INSERT INTO platform.permission(code, description)
VALUES
  ('tenant.read', 'Read tenant'),
  ('tenant.manage', 'Manage tenant'),
  ('member.manage', 'Manage tenant membership'),
  ('organization.read', 'Read organization'),
  ('organization.manage', 'Manage organization'),
  ('workspace.read', 'Read workspace'),
  ('workspace.manage', 'Manage workspace'),
  ('workspace.member.manage', 'Manage workspace membership')
ON CONFLICT (code) DO NOTHING;
