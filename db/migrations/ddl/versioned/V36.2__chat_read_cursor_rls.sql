-- DDL V36.2: platform.chat_read_cursor (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_read_cursor ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_read_cursor FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_read_cursor
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
