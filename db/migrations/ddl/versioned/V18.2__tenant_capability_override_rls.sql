-- DDL V18.2: platform.tenant_capability_override (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.tenant_capability_override ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.tenant_capability_override FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.tenant_capability_override
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
