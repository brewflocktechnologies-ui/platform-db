-- DDL V7.3: chat_channel row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant)

-- RLS context must be set via SET LOCAL app.tenant_id within each transaction. Never use session-scoped SET with pooled connections.
ALTER TABLE platform.chat_channel ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_channel FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_channel FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
