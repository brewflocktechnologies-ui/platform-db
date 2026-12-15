-- DDL V28.1: platform.chat_contact (ddl)
-- Source: PRODUCTOPS-17

CREATE TABLE platform.chat_contact (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  platform_user_id uuid REFERENCES platform.platform_user(id),
  display_name text,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id)
);
