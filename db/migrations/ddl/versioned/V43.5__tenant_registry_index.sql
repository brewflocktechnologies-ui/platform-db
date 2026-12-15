-- DDL V43.5: platform.tenant (index)
-- Source: PRODUCTOPS-19

-- The registry lists tenants by status, newest first.
CREATE INDEX ix_tenant_status_created ON platform.tenant(status, created_at DESC);
