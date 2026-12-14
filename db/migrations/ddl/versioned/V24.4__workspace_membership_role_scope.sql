-- DDL V24.4: platform.workspace_membership (constraint)
-- Source: PRODUCTOPS-11

-- A membership takes only a role of its own level.
ALTER TABLE platform.workspace_membership ADD COLUMN role_scope text NOT NULL GENERATED ALWAYS AS ('WORKSPACE') STORED;
ALTER TABLE platform.workspace_membership
  ADD CONSTRAINT fk_workspace_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role (code, scope);
