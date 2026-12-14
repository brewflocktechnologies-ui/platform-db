-- DDL V19.2: platform.tenant_audit_event (index)
-- Source: PRODUCTOPS-9

CREATE INDEX ix_audit_tenant_time ON platform.tenant_audit_event(tenant_id, created_at DESC);
