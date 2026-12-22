-- DDL V70.2: agent.agent (rls)
-- Source: platform-aiagent, agent registry

ALTER TABLE agent.agent ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.agent FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.agent
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
