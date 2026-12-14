-- DDL V9.1: platform.role (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.role (
  code text PRIMARY KEY,
  scope text NOT NULL CHECK (scope IN ('TENANT', 'ORGANIZATION', 'WORKSPACE')),
  description text NOT NULL,
  created_by text,
  updated_by text,
  comments text
);
