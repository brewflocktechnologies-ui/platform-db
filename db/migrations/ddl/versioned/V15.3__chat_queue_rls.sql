-- DDL V15.3: chat_queue row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_queue

ALTER TABLE platform.chat_queue ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_queue FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_queue FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
