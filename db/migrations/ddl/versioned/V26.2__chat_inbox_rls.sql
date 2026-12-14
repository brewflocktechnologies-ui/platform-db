-- DDL V26.2: platform.chat_inbox (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_inbox ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_inbox FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_inbox
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
