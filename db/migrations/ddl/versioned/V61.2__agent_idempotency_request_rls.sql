-- DDL V61.2: agent.idempotency_request (rls)
-- Source: platform-aiagent, Phase 4

ALTER TABLE agent.idempotency_request ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.idempotency_request FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.idempotency_request
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
