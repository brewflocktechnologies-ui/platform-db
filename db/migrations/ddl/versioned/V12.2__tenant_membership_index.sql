-- DDL V12.2: platform.tenant_membership (index)
-- Source: PRODUCTOPS-9

CREATE INDEX ix_tenant_member_user ON platform.tenant_membership(user_id, tenant_id);
