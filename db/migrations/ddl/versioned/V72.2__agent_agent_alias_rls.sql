-- DDL V72.2: agent.agent_alias (rls)
-- Source: platform-aiagent, agent registry

ALTER TABLE agent.agent_alias ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.agent_alias FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.agent_alias
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
