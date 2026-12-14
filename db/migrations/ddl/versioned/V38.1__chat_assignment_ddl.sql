-- DDL V38.1: platform.chat_assignment (ddl)
-- Source: PRODUCTOPS-17

CREATE TABLE platform.chat_assignment (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  queue_entry_id uuid NOT NULL,
  agent_user_id uuid NOT NULL,
  status text NOT NULL CHECK (status IN ('OFFERED', 'ACTIVE', 'DECLINED', 'EXPIRED', 'RELEASED', 'REVOKED')),
  source text NOT NULL CHECK (source IN ('AUTO', 'MANUAL_PICK')),
  offered_at timestamptz,
  offer_expires_at timestamptz,
  accepted_at timestamptz,
  released_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id, queue_entry_id) REFERENCES platform.chat_queue_entry(tenant_id, workspace_id, conversation_id, id),
  FOREIGN KEY (tenant_id, agent_user_id) REFERENCES platform.chat_agent(tenant_id, user_id),
  FOREIGN KEY (tenant_id, workspace_id, agent_user_id) REFERENCES platform.workspace_membership(tenant_id, workspace_id, user_id),
  CHECK (status <> 'OFFERED' OR offer_expires_at IS NOT NULL)
);
