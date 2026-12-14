-- DDL V27.2: platform.chat_widget_site (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_widget_site ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_widget_site FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_widget_site
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
