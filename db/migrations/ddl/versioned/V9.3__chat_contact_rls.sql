-- DDL V9.3: chat_contact row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_contact

ALTER TABLE platform.chat_contact ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_contact FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_contact FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
