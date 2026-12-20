-- DDL V45.4: platform.design_system (grant)
-- Source: studio-postgres-port-plan.md, Phase 1

-- No DELETE: a system is removed by setting deleted_at.
GRANT SELECT, INSERT, UPDATE ON platform.design_system TO platform_app_rw;
