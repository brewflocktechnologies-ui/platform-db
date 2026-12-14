-- DDL V6.1: platform.capability (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.capability (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  description text,
  created_by text,
  updated_by text,
  comments text
);
