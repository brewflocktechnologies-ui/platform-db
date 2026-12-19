-- DDL V53.3: agent.budget_balance (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.budget_balance ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.budget_balance FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.budget_balance
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
