-- DDL V24.3: platform.organization_membership (constraint)
-- Source: PRODUCTOPS-11

-- A membership takes only a role of its own level.
ALTER TABLE platform.organization_membership ADD COLUMN role_scope text NOT NULL GENERATED ALWAYS AS ('ORGANIZATION') STORED;
ALTER TABLE platform.organization_membership
  ADD CONSTRAINT fk_organization_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role (code, scope);
