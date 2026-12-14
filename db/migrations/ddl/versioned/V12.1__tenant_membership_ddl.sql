-- DDL V12.1: platform.tenant_membership (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.tenant_membership (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  role_code text NOT NULL REFERENCES platform.role(code),
  status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('INVITED', 'ACTIVE', 'REVOKED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  revoked_at timestamptz,
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, user_id)
);
