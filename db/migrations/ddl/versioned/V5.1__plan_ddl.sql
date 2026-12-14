-- DDL V5.1: platform.plan (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.plan (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id uuid NOT NULL REFERENCES platform.product(id),
  code text NOT NULL,
  name text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (product_id, code),
  UNIQUE (id, product_id)
);
