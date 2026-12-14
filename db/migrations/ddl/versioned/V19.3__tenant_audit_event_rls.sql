-- DDL V19.3: platform.tenant_audit_event (rls)
-- Source: PRODUCTOPS-9

ALTER TABLE platform.tenant_audit_event ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.tenant_audit_event FORCE ROW LEVEL SECURITY;
CREATE POLICY tenant_scope ON platform.tenant_audit_event
  FOR ALL
  USING (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);
