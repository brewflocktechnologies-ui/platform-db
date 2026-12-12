-- DDL V10.3: chat_contact_identity row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_contact_identity

ALTER TABLE platform.chat_contact_identity ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_contact_identity FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_contact_identity FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
