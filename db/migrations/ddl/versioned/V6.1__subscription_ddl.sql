-- DDL V6.1: subscription (from PRODUCTOPS-1, platform schema)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant)

CREATE TABLE platform.subscription (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id UUID NOT NULL REFERENCES platform.tenant(id) ON DELETE CASCADE,
  status VARCHAR(30) NOT NULL,
  created_by VARCHAR(255) NOT NULL,
  updated_by VARCHAR(255) NOT NULL
);
