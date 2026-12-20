-- DDL V47.3: platform.design_system_font (grant)
-- Source: studio-postgres-port-plan.md, Phase 1

-- No DELETE: a font is removed by setting deleted_at.
GRANT SELECT, INSERT, UPDATE ON platform.design_system_font TO platform_app_rw;
