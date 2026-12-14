-- DDL V35.3: platform.chat_message (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_message ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_message FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_message
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
