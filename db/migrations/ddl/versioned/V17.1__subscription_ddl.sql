-- DDL V17.1: platform.subscription (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.subscription (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  product_id uuid NOT NULL REFERENCES platform.product(id),
  plan_id uuid NOT NULL,
  status text NOT NULL DEFAULT 'TRIAL' CHECK (status IN ('TRIAL', 'ACTIVE', 'PAST_DUE', 'CANCELLED', 'EXPIRED')),
  starts_at timestamptz NOT NULL DEFAULT now(),
  ends_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  FOREIGN KEY (plan_id, product_id) REFERENCES platform.plan(id, product_id)
);
