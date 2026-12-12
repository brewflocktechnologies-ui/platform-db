-- DDL V11.3: chat_visitor_session row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_visitor_session

ALTER TABLE platform.chat_visitor_session ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_visitor_session FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_visitor_session FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
