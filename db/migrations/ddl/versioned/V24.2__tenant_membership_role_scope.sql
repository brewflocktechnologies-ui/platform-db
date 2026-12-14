-- DDL V24.2: platform.tenant_membership (constraint)
-- Source: PRODUCTOPS-11

-- A membership takes only a role of its own level.
ALTER TABLE platform.tenant_membership ADD COLUMN role_scope text NOT NULL GENERATED ALWAYS AS ('TENANT') STORED;
ALTER TABLE platform.tenant_membership
  ADD CONSTRAINT fk_tenant_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role (code, scope);
