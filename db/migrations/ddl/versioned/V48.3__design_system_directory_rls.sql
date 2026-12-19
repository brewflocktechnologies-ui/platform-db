-- DDL V48.3: platform.design_system_directory (rls)
-- Source: studio-postgres-port-plan.md, Phase 1

ALTER TABLE platform.design_system_directory ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.design_system_directory FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.design_system_directory
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- adr-002 style exception: a public request has no tenant yet. It may read the ids of published systems, nothing else.
CREATE POLICY public_lookup ON platform.design_system_directory
  FOR SELECT
  USING (NULLIF(current_setting('app.tenant_id', true), '') IS NULL AND published);
