-- DML V11.1: who may set a tenant's support mode
-- Requires: the DDL stream
-- Source: PRODUCTOPS-14

INSERT INTO platform.permission(code, description)
VALUES ('support.manage', 'Change the support settings of a tenant')
ON CONFLICT (code) DO NOTHING;

INSERT INTO platform.role_permission(role_code, permission_code)
VALUES ('TENANT_OWNER', 'support.manage'), ('TENANT_ADMIN', 'support.manage')
ON CONFLICT DO NOTHING;
