-- DML V1.2: seed qa-team tenant
-- Stream: DML
-- Purpose: Insert one more tenant record
-- Requires: DDL V1.1 (tenant table)

INSERT INTO platform.tenant (tenant_key, name, status, primary_domain, created_by, updated_by) VALUES
    ('qa-team', 'QA Team', 'ACTIVE', 'qa.example.com', 'system', 'system')
ON CONFLICT (tenant_key) DO NOTHING;
