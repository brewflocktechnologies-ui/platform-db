-- DDL V22.3: chat_attachment row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_attachment

ALTER TABLE platform.chat_attachment ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_attachment FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_attachment FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
