-- DDL V1.1: platform.tenant (ddl)
-- Source: PRODUCTOPS-9

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE SCHEMA IF NOT EXISTS platform;

CREATE TABLE platform.tenant (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_key text NOT NULL UNIQUE,
  name text NOT NULL,
  status text NOT NULL DEFAULT 'PROVISIONING' CHECK (status IN ('PROVISIONING', 'ACTIVE', 'SUSPENDED', 'ARCHIVED', 'DELETED')),
  security_version integer NOT NULL DEFAULT 1 CHECK (security_version > 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  created_by text,
  updated_by text,
  comments text,
  CHECK (tenant_key ~ '^[a-z][a-z0-9-]{2,62}$')
);
