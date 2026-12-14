-- DDL V15.3: platform.workspace (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.workspace ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.workspace FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.workspace
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
