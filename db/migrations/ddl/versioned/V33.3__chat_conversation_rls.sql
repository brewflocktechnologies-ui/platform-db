-- DDL V33.3: platform.chat_conversation (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_conversation ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_conversation FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_conversation
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
