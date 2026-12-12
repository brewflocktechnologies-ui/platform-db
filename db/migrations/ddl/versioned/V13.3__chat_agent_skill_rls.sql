-- DDL V13.3: chat_agent_skill row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_agent_skill

ALTER TABLE platform.chat_agent_skill ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_agent_skill FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_agent_skill FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
