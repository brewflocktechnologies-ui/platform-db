-- DDL V7.1: chat_channel DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant)

-- Chat domain migration. Requires platform.tenant. workspace_id and user_id are plain uuid columns with no FK until the review gates below are resolved.
-- Run with a dedicated migration role; application role must not own tables or have BYPASSRLS.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE platform.chat_channel (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  workspace_id uuid NOT NULL,
  name text NOT NULL,
  kind text NOT NULL DEFAULT 'WEBSITE_WIDGET',
  allowed_origins jsonb NOT NULL DEFAULT '[]'::jsonb,
  enabled boolean NOT NULL DEFAULT true,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);
