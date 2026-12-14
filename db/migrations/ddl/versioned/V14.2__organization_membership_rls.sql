-- DDL V14.2: platform.organization_membership (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.organization_membership ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.organization_membership FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.organization_membership
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
