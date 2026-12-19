-- DDL V51.3: agent.approval (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.approval ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.approval FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.approval
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
