-- DDL V20.1: platform.tenant_outbox (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.tenant_outbox (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  event_type text NOT NULL,
  aggregate_id uuid NOT NULL,
  payload jsonb NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  published_at timestamptz,
  attempts integer NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id)
);
