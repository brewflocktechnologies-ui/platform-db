-- DML V13.1: who may manage a tenant's design systems
-- Requires: the DDL stream
-- Source: studio-postgres-port-plan.md, Phase 1

INSERT INTO platform.permission(code, description)
VALUES ('design.manage', 'Create, edit, publish and delete design systems, fonts and widget look-and-feel')
ON CONFLICT (code) DO NOTHING;

INSERT INTO platform.role_permission(role_code, permission_code)
VALUES ('TENANT_OWNER', 'design.manage'), ('TENANT_ADMIN', 'design.manage')
ON CONFLICT DO NOTHING;
