-- DDL V44.1: platform.chat_widget_config (ddl)
-- Source: PRODUCTOPS-40

-- settings holds the widget's data-* look-and-feel attributes (name -> string): configuration, not a credential.
CREATE TABLE platform.chat_widget_config (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  widget_site_id uuid NOT NULL,
  settings jsonb NOT NULL DEFAULT '{}'::jsonb
    CHECK (jsonb_typeof(settings) = 'object' AND octet_length(settings::text) <= 32768),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, widget_site_id),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, widget_site_id) REFERENCES platform.chat_widget_site(tenant_id, workspace_id, id)
);
