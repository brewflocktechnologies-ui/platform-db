-- DDL V60.3: agent.reservation (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.reservation ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.reservation FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.reservation
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
