-- DDL V58.2: agent.knowledge_source (rls)
-- Source: platform-aiagent, Phase 3

ALTER TABLE agent.knowledge_source ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.knowledge_source FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.knowledge_source
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
