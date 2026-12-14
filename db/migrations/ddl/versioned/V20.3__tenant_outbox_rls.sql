-- DDL V20.3: platform.tenant_outbox (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.tenant_outbox ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.tenant_outbox FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.tenant_outbox
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
