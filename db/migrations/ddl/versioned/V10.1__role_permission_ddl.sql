-- DDL V10.1: platform.role_permission (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.role_permission (
  role_code text NOT NULL REFERENCES platform.role(code),
  permission_code text NOT NULL REFERENCES platform.permission(code),
  created_by text,
  updated_by text,
  comments text,
  PRIMARY KEY (role_code, permission_code)
);
