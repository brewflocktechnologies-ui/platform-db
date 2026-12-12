-- DDL V4.1: role (from PRODUCTOPS-1, platform schema)
-- Stream: DDL
-- Requires: DDL V1.1 (platform schema)

CREATE TABLE platform.role (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  role_code VARCHAR(100) NOT NULL UNIQUE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  created_by VARCHAR(255) NOT NULL,
  updated_by VARCHAR(255) NOT NULL
);
