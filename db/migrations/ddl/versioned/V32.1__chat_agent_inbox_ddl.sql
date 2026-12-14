-- DDL V32.1: platform.chat_agent_inbox (ddl)
-- Source: PRODUCTOPS-17

CREATE TABLE platform.chat_agent_inbox (
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  user_id uuid NOT NULL,
  enabled boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  PRIMARY KEY (tenant_id, inbox_id, user_id),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, user_id) REFERENCES platform.workspace_membership(tenant_id, workspace_id, user_id),
  FOREIGN KEY (tenant_id, user_id) REFERENCES platform.chat_agent(tenant_id, user_id)
);
