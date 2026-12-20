-- DDL V54.3: agent.message (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.message ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.message FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.message
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
