-- DDL V25.3: chat_outbox_event row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_outbox_event

ALTER TABLE platform.chat_outbox_event ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_outbox_event FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_outbox_event FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
