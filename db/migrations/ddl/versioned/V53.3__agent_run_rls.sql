-- DDL V53.3: agent.run (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.run ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.run FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.run
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
