-- DDL V11.1: platform.tenant_settings (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.tenant_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  settings jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id),
  UNIQUE (tenant_id, id)
);
