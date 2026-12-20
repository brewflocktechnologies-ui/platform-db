-- DDL V55.3: agent.run_event (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.run_event ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.run_event FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.run_event
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
