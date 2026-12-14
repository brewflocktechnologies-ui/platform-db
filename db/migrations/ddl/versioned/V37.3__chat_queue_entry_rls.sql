-- DDL V37.3: platform.chat_queue_entry (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_queue_entry ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_queue_entry FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_queue_entry
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
