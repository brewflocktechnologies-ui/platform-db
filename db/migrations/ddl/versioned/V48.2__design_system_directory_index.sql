-- DDL V48.2: platform.design_system_directory (index)
-- Source: studio-postgres-port-plan.md, Phase 1

-- The font route finds a tenant by tenant_key.
CREATE INDEX ix_design_system_directory_tenant_key ON platform.design_system_directory(tenant_key) WHERE published;
CREATE INDEX ix_design_system_directory_tenant ON platform.design_system_directory(tenant_id);
