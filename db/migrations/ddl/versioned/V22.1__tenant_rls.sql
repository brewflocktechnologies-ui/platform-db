-- DDL V22.1: platform.tenant (rls)
-- Source: PRODUCTOPS-11

ALTER TABLE platform.tenant ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.tenant FORCE ROW LEVEL SECURITY;

-- The application reads and writes only the tenant named in the transaction.
CREATE POLICY tenant_scope ON platform.tenant
  FOR ALL
  USING (id = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
  WITH CHECK (id = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

-- "Which tenants am I in": only while no tenant is selected, and only tenants with an active membership.
CREATE POLICY member_read ON platform.tenant
  FOR SELECT
  USING (NULLIF(current_setting('app.tenant_id', true), '') IS NULL
         AND EXISTS (SELECT 1 FROM platform.tenant_membership m
                     WHERE m.tenant_id = tenant.id
                       AND m.user_id = NULLIF(current_setting('app.user_id', true), '')::uuid
                       AND m.status = 'ACTIVE'));
