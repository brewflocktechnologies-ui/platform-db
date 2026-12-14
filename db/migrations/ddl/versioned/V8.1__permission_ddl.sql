-- DDL V8.1: platform.permission (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.permission (
  code text PRIMARY KEY,
  description text NOT NULL,
  created_by text,
  updated_by text,
  comments text
);
