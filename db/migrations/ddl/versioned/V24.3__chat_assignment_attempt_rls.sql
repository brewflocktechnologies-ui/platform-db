-- DDL V24.3: chat_assignment_attempt row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_assignment_attempt

ALTER TABLE platform.chat_assignment_attempt ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_assignment_attempt FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_assignment_attempt FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
