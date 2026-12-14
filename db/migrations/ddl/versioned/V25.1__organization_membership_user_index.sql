-- DDL V25.1: platform.organization_membership (index)
-- Source: PRODUCTOPS-12

-- Revoking a user finds their organization memberships by user
CREATE INDEX ix_organization_member_user ON platform.organization_membership(tenant_id, user_id);
