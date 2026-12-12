-- DDL V1.1: tenant table
-- Stream: DDL
-- Purpose: Create platform schema and platform.tenant table

CREATE SCHEMA IF NOT EXISTS platform;

CREATE TABLE platform.tenant (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_key VARCHAR(100) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    status VARCHAR(30) NOT NULL,
    primary_domain VARCHAR(255),
    created_by VARCHAR(255) NOT NULL,
    updated_by VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE platform.tenant IS 'Multi-tenant organization container. Each tenant represents an independent organization with isolated data.';
COMMENT ON COLUMN platform.tenant.id IS 'Unique tenant identifier (UUID). Generated automatically.';
COMMENT ON COLUMN platform.tenant.tenant_key IS 'Unique machine-readable identifier for the tenant. Used for API access and routing.';
COMMENT ON COLUMN platform.tenant.name IS 'Human-readable name of the tenant organization.';
COMMENT ON COLUMN platform.tenant.status IS 'Current status of the tenant (ACTIVE, INACTIVE, SUSPENDED, etc.).';
COMMENT ON COLUMN platform.tenant.primary_domain IS 'Primary domain associated with the tenant for routing and identity purposes.';
COMMENT ON COLUMN platform.tenant.created_by IS 'Username or system identifier of who created this tenant record.';
COMMENT ON COLUMN platform.tenant.updated_by IS 'Username or system identifier of who last modified this tenant record.';
COMMENT ON COLUMN platform.tenant.created_at IS 'Timestamp when the tenant was created (UTC).';
COMMENT ON COLUMN platform.tenant.updated_at IS 'Timestamp when the tenant was last modified (UTC).';
