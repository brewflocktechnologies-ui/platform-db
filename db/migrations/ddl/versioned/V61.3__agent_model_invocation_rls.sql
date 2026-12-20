-- DDL V61.3: agent.model_invocation (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.model_invocation ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.model_invocation FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.model_invocation
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
