-- DDL V60.2: agent.tool_execution (rls)
-- Source: platform-aiagent, Phase 4

ALTER TABLE agent.tool_execution ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.tool_execution FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.tool_execution
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
