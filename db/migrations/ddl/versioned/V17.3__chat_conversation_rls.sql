-- DDL V17.3: chat_conversation row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_conversation

ALTER TABLE platform.chat_conversation ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_conversation FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_conversation FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
