-- DDL V4.1: platform.product (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.product (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_by text,
  updated_by text,
  comments text
);
