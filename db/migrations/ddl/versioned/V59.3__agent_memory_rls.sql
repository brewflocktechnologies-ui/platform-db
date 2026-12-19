-- DDL V59.3: agent.memory_episode, agent.memory_fact (rls)
-- Source: platform-aiagent, Phase 3

ALTER TABLE agent.memory_episode ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.memory_episode FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.memory_episode
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

ALTER TABLE agent.memory_fact ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.memory_fact FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.memory_fact
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
