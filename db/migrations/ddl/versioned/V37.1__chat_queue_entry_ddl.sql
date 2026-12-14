-- DDL V37.1: platform.chat_queue_entry (ddl)
-- Source: PRODUCTOPS-17

CREATE TABLE platform.chat_queue_entry (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  status text NOT NULL DEFAULT 'WAITING' CHECK (status IN ('WAITING', 'OFFERED', 'CONSUMED', 'CANCELLED')),
  queued_at timestamptz NOT NULL DEFAULT now(),
  next_attempt_at timestamptz NOT NULL DEFAULT now(),
  attempt_count integer NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
  last_declined_user_id uuid,
  version bigint NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, workspace_id, id),
  -- lets an assignment require a queue entry of its own conversation
  UNIQUE (tenant_id, workspace_id, conversation_id, id),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, last_declined_user_id) REFERENCES platform.chat_agent(tenant_id, user_id)
);
