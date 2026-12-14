-- DDL V38.3: platform.chat_assignment (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_assignment ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_assignment FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_assignment
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
