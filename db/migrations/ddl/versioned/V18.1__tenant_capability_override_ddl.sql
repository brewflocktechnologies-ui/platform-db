-- DDL V18.1: platform.tenant_capability_override (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.tenant_capability_override (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  capability_id uuid NOT NULL REFERENCES platform.capability(id),
  enabled boolean NOT NULL,
  limit_value bigint CHECK (limit_value >= 0),
  reason text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, capability_id)
);
