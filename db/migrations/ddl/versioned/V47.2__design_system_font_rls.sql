-- DDL V47.2: platform.design_system_font (rls)
-- Source: studio-postgres-port-plan.md, Phase 1

ALTER TABLE platform.design_system_font ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.design_system_font FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.design_system_font
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
