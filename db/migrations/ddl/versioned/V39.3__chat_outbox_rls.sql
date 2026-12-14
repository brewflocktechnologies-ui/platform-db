-- DDL V39.3: platform.chat_outbox (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_outbox ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_outbox FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_outbox
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
