-- DDL V44.2: platform.chat_widget_config (rls)
-- Source: PRODUCTOPS-40

ALTER TABLE platform.chat_widget_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_widget_config FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_widget_config
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
