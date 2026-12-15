-- DDL V40.3: platform.chat_pending_work (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_pending_work ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_pending_work FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_pending_work
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- adr-002: a background worker finds the tenants with due work before it selects one. Reads only.
CREATE POLICY unscoped_read ON platform.chat_pending_work
  FOR SELECT
  USING (NULLIF(current_setting('app.tenant_id', true), '') IS NULL);
