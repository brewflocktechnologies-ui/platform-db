-- DDL V5.1: workspace (from PRODUCTOPS-1, platform schema)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant), DDL V2.1 (platform.organization)

CREATE TABLE platform.workspace (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id UUID NOT NULL REFERENCES platform.tenant(id) ON DELETE CASCADE,
  organization_id UUID NOT NULL REFERENCES platform.organization(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  status VARCHAR(30) NOT NULL,
  created_by VARCHAR(255) NOT NULL,
  updated_by VARCHAR(255) NOT NULL
);
