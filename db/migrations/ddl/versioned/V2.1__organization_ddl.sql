-- DDL V2.1: organization (from PRODUCTOPS-1, platform schema)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant)

CREATE TABLE platform.organization (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id UUID NOT NULL REFERENCES platform.tenant(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  status VARCHAR(30) NOT NULL,
  created_by VARCHAR(255) NOT NULL,
  updated_by VARCHAR(255) NOT NULL
);
