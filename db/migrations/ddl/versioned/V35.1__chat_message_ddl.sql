-- DDL V35.1: platform.chat_message (ddl)
-- Source: PRODUCTOPS-17

-- The unique sequence key also serves message history; no separate history index.
CREATE TABLE platform.chat_message (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  participant_id uuid NOT NULL,
  conversation_seq bigint NOT NULL CHECK (conversation_seq > 0),
  client_message_id uuid,
  request_hash bytea,
  message_type text NOT NULL DEFAULT 'TEXT' CHECK (message_type IN ('TEXT', 'SYSTEM')),
  body text NOT NULL CHECK (octet_length(body) <= 8192),
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, conversation_id, conversation_seq),
  CHECK ((client_message_id IS NULL) = (request_hash IS NULL)),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id, participant_id) REFERENCES platform.chat_participant(tenant_id, workspace_id, conversation_id, id)
);
