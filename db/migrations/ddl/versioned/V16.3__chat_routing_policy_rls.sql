-- DDL V16.3: chat_routing_policy row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_routing_policy

ALTER TABLE platform.chat_routing_policy ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_routing_policy FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_routing_policy FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
