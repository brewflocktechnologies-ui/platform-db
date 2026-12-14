-- DDL V36.1: platform.chat_read_cursor (ddl)
-- Source: PRODUCTOPS-17

CREATE TABLE platform.chat_read_cursor (
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  participant_id uuid NOT NULL,
  last_read_seq bigint NOT NULL DEFAULT 0 CHECK (last_read_seq >= 0),
  last_read_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  PRIMARY KEY (tenant_id, conversation_id, participant_id),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id, participant_id) REFERENCES platform.chat_participant(tenant_id, workspace_id, conversation_id, id)
);
