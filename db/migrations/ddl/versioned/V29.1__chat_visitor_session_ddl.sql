-- DDL V29.1: platform.chat_visitor_session (ddl)
-- Source: PRODUCTOPS-17

-- token_hash is the SHA-256 of the session token; the token itself is never stored (adr-001).
CREATE TABLE platform.chat_visitor_session (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  widget_site_id uuid NOT NULL,
  contact_id uuid NOT NULL,
  token_hash bytea NOT NULL,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, token_hash),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, widget_site_id) REFERENCES platform.chat_widget_site(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact(tenant_id, workspace_id, id)
);
