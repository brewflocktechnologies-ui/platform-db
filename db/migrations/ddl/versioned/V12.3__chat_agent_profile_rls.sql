-- DDL V12.3: chat_agent_profile row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_agent_profile

ALTER TABLE platform.chat_agent_profile ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_agent_profile FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_agent_profile FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
