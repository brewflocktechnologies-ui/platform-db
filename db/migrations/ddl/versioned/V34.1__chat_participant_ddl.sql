-- DDL V34.1: platform.chat_participant (ddl)
-- Source: PRODUCTOPS-17

CREATE TABLE platform.chat_participant (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  participant_type text NOT NULL CHECK (participant_type IN ('CUSTOMER', 'AGENT', 'SYSTEM')),
  contact_id uuid,
  user_id uuid,
  joined_at timestamptz NOT NULL DEFAULT now(),
  left_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, workspace_id, id),
  -- lets messages and read cursors require a participant of their own conversation
  UNIQUE (tenant_id, workspace_id, conversation_id, id),
  CHECK ((participant_type = 'CUSTOMER' AND contact_id IS NOT NULL AND user_id IS NULL)
      OR (participant_type = 'AGENT' AND user_id IS NOT NULL AND contact_id IS NULL)
      OR (participant_type = 'SYSTEM' AND contact_id IS NULL AND user_id IS NULL)),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership(tenant_id, user_id),
  FOREIGN KEY (tenant_id, workspace_id, user_id) REFERENCES platform.workspace_membership(tenant_id, workspace_id, user_id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id, contact_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id, contact_id)
);
