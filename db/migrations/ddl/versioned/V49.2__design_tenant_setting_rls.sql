-- DDL V49.2: platform.design_tenant_setting (rls)
-- Source: studio-postgres-port-plan.md, Phase 1

ALTER TABLE platform.design_tenant_setting ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.design_tenant_setting FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.design_tenant_setting
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
