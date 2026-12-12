-- DDL V23.3: chat_conversation_event row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_conversation_event

ALTER TABLE platform.chat_conversation_event ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_conversation_event FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_conversation_event FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
