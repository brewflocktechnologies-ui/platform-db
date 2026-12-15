-- DDL V28.3: platform.chat_contact (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_contact ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_contact FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_contact
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
