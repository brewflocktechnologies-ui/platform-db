-- DDL V16.2: platform.workspace_membership (index)
-- Source: PRODUCTOPS-9

CREATE INDEX ix_workspace_member_user ON platform.workspace_membership(tenant_id, user_id);
