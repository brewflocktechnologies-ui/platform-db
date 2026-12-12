-- DML V1.1: seed tenant reference data
-- Stream: DML
-- Purpose: Populate initial tenant reference data
-- Requires: DDL V1.1 (tenant table)

INSERT INTO platform.tenant (tenant_key, name, status, primary_domain, created_by, updated_by) VALUES
    ('default-org', 'Default Organization', 'ACTIVE', 'example.com', 'system', 'system'),
    ('eng-team', 'Engineering Team', 'ACTIVE', 'eng.example.com', 'system', 'system'),
    ('data-science', 'Data Science Team', 'ACTIVE', 'data.example.com', 'system', 'system')
ON CONFLICT (tenant_key) DO NOTHING;
