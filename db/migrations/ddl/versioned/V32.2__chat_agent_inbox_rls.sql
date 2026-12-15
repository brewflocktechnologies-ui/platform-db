-- DDL V32.2: platform.chat_agent_inbox (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_agent_inbox ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_agent_inbox FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_agent_inbox
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
