-- DDL V56.3: agent.pending_work (rls)
-- Source: platform-aiagent, Phase 2

ALTER TABLE agent.pending_work ENABLE ROW LEVEL SECURITY;
ALTER TABLE agent.pending_work FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON agent.pending_work
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- A background task finds due work before it enters the row's tenant. Reads only; every change to a row
-- is made inside its tenant.
CREATE POLICY unscoped_read ON agent.pending_work
  FOR SELECT
  USING (NULLIF(current_setting('app.tenant_id', true), '') IS NULL);
