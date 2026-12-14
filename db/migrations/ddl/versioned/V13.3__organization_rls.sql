-- DDL V13.3: platform.organization (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.organization ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.organization FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.organization
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
