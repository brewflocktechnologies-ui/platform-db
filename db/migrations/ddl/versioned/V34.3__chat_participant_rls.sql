-- DDL V34.3: platform.chat_participant (rls)
-- Source: PRODUCTOPS-17

ALTER TABLE platform.chat_participant ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.chat_participant FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.chat_participant
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
