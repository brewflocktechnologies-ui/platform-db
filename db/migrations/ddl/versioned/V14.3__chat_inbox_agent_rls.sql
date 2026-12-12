-- DDL V14.3: chat_inbox_agent row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_inbox_agent

ALTER TABLE platform.chat_inbox_agent ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_inbox_agent FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_inbox_agent FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
