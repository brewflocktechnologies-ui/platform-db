-- DDL V1.2: tenant indexes
-- Stream: DDL
-- Purpose: Index platform.tenant lookup columns
-- Requires: DDL V1.1 (tenant table)

CREATE INDEX idx_tenant_key ON platform.tenant(tenant_key);
CREATE INDEX idx_tenant_status ON platform.tenant(status);
