-- DDL V16.3: platform.workspace_membership (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.workspace_membership ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.workspace_membership FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.workspace_membership
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
