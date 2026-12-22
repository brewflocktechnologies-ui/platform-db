-- DDL V71.2: agent.agent_version (rls)
-- Source: platform-aiagent, agent registry

ALTER TABLE agent.agent_version ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.agent_version FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.agent_version
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
