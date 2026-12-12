-- DDL V26.3: chat_event_consumer_checkpoint row-level security
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_event_consumer_checkpoint

ALTER TABLE platform.chat_event_consumer_checkpoint ENABLE ROW LEVEL SECURITY;

ALTER TABLE platform.chat_event_consumer_checkpoint FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON platform.chat_event_consumer_checkpoint FOR ALL USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid) WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- REVIEW GATE: Add composite (tenant_id,workspace_id) FK to public.workspace after confirming its UNIQUE(tenant_id,id) constraint.
-- REVIEW GATE: chat_agent_profile.user_id must be validated against tenant membership by application/OpenFGA; platform_user is global.
-- REVIEW GATE: Use a restricted outbox publisher role and scoped transactions; do not bypass RLS for normal runtime.
