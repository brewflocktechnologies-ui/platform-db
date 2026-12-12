-- DDL V21.3: chat_message_receipt row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_message_receipt

ALTER TABLE platform.chat_message_receipt ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_message_receipt FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_message_receipt FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
