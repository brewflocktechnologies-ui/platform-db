-- DDL V62.2: agent.budget (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.budget ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.budget FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.budget
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
