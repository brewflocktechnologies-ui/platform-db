-- DDL V13.2: platform.organization (index)
-- Source: PRODUCTOPS-9

CREATE INDEX ix_org_tenant ON platform.organization(tenant_id);
