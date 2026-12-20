-- DDL V45.2: platform.design_system (index)
-- Source: studio-postgres-port-plan.md, Phase 1

-- A tenant has one live default system.
CREATE UNIQUE INDEX ux_design_system_one_default ON platform.design_system(tenant_id) WHERE is_default AND deleted_at IS NULL;
