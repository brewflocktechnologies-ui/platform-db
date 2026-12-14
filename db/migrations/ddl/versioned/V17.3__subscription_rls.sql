-- DDL V17.3: platform.subscription (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.subscription ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.subscription FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.subscription
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
