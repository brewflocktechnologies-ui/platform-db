-- DDL V27.1: platform.chat_widget_site (ddl)
-- Source: PRODUCTOPS-17

-- public_key is <tenantId>.<random> (adr-001): configuration, not a credential.
CREATE TABLE platform.chat_widget_site (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  name text NOT NULL,
  public_key text NOT NULL UNIQUE,
  allowed_origins text[] NOT NULL DEFAULT '{}',
  allow_anonymous boolean NOT NULL DEFAULT false,
  enabled boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, workspace_id, id),
  -- bootstrap takes the tenant from the key's prefix, so a key cannot name another tenant
  CHECK (starts_with(public_key, tenant_id::text || '.')),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, workspace_id, id)
);
