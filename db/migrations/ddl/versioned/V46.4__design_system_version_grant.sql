-- DDL V46.4: platform.design_system_version (grant)
-- Source: studio-postgres-port-plan.md, Phase 1

-- No UPDATE and no DELETE: a published version never changes and is never removed.
GRANT SELECT, INSERT ON platform.design_system_version TO platform_app_rw;
