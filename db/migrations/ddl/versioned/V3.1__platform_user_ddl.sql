-- DDL V3.1: platform_user (from PRODUCTOPS-1, platform schema)
-- Stream: DDL
-- Requires: DDL V1.1 (platform schema)

CREATE TABLE platform.platform_user (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  keycloak_user_id VARCHAR(255) NOT NULL UNIQUE,
  email VARCHAR(320) NOT NULL UNIQUE,
  display_name VARCHAR(255),
  status VARCHAR(30) NOT NULL,
  created_by VARCHAR(255) NOT NULL,
  updated_by VARCHAR(255) NOT NULL
);
