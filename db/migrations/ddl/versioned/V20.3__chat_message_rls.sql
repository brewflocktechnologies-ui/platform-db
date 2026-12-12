-- DDL V20.3: chat_message row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_message

ALTER TABLE platform.chat_message ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_message FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_message FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
