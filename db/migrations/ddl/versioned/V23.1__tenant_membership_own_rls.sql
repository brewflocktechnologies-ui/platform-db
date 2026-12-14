-- DDL V23.1: platform.tenant_membership (rls)
-- Source: PRODUCTOPS-11

-- A signed-in user may list their own memberships before choosing a tenant; never write through this.
CREATE POLICY own_memberships ON platform.tenant_membership
  FOR SELECT
  USING (NULLIF(current_setting('app.tenant_id', true), '') IS NULL
         AND user_id = NULLIF(current_setting('app.user_id', true), '')::uuid);
