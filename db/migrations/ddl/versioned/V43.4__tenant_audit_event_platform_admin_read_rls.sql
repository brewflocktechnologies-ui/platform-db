-- DDL V43.4: platform.tenant_audit_event (rls)
-- Source: PRODUCTOPS-19

-- A platform administrator's list of all tenants (the registry): read only, and only while the application has
-- verified the platform-admin role and set app.platform_admin to 'on'. Never combined with a selected tenant.
CREATE POLICY platform_admin_read ON platform.tenant_audit_event
  FOR SELECT
  USING (NULLIF(current_setting('app.tenant_id', true), '') IS NULL
         AND current_setting('app.platform_admin', true) = 'on');
