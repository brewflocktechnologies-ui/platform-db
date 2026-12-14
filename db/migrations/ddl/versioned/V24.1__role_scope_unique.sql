-- DDL V24.1: platform.role (constraint)
-- Source: PRODUCTOPS-11

ALTER TABLE platform.role ADD CONSTRAINT uq_role_code_scope UNIQUE (code, scope);
