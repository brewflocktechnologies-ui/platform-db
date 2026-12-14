-- DDL V12.3: platform.tenant_membership (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.tenant_membership ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.tenant_membership FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.tenant_membership
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
