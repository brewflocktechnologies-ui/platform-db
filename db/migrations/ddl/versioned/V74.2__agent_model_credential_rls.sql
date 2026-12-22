-- DDL V74.2: agent.model_credential (rls)
-- Source: platform-aiagent, a tenant's own provider key

ALTER TABLE agent.model_credential ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.model_credential FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.model_credential
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
