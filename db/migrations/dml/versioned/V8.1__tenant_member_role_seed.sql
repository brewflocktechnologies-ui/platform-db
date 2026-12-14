-- DML V8.1: the tenant-level role for ordinary members
-- Requires: the DDL stream
-- Source: PRODUCTOPS-11

INSERT INTO platform.role(code, scope, description)
VALUES ('TENANT_MEMBER', 'TENANT', 'Tenant member')
ON CONFLICT (code) DO NOTHING;

INSERT INTO platform.role_permission(role_code, permission_code)
VALUES ('TENANT_MEMBER', 'tenant.read')
ON CONFLICT DO NOTHING;
