-- DDL V31.3: platform.chat_agent_session (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_agent_session ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_agent_session FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_agent_session
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
