-- DDL V14.1: platform.organization_membership (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.organization_membership (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  organization_id uuid NOT NULL,
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  role_code text NOT NULL REFERENCES platform.role(code),
  status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'REVOKED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, organization_id, user_id),
  FOREIGN KEY (tenant_id, organization_id) REFERENCES platform.organization(tenant_id, id),
  FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership(tenant_id, user_id)
);
