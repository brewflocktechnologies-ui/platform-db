-- DDL V46.2: platform.design_system_version (index)
-- Source: studio-postgres-port-plan.md, Phase 1

-- Version lists, newest first.
CREATE INDEX ix_design_system_version_list ON platform.design_system_version(tenant_id, design_system_id, published_at DESC);
