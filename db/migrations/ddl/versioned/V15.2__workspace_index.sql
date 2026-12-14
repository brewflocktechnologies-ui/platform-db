-- DDL V15.2: platform.workspace (index)
-- Source: PRODUCTOPS-9

CREATE INDEX ix_workspace_tenant_org ON platform.workspace(tenant_id, organization_id);
