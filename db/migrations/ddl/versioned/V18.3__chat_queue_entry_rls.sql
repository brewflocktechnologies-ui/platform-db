-- DDL V18.3: chat_queue_entry row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_queue_entry

ALTER TABLE platform.chat_queue_entry ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_queue_entry FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_queue_entry FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
