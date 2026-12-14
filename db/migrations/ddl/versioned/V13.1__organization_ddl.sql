-- DDL V13.1: platform.organization (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.organization (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  name text NOT NULL,
  status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'SUSPENDED', 'ARCHIVED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id)
);
