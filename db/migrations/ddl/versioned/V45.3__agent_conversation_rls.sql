-- DDL V45.3: agent.conversation (rls)
-- Source: platform-aiagent, Phase 1

ALTER TABLE agent.conversation ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.conversation FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.conversation
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
