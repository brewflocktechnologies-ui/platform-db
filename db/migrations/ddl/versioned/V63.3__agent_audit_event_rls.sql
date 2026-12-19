-- DDL V63.3: agent.audit_event (rls)
-- Source: platform-aiagent, Phase 4

ALTER TABLE agent.audit_event ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.audit_event FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.audit_event
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
