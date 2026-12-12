-- DDL V17.1: chat_conversation DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_conversation

CREATE TABLE platform.chat_conversation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  workspace_id uuid NOT NULL,
  channel_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  contact_id uuid NOT NULL,
  status text NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN','PENDING','RESOLVED','CLOSED')),
  assignment_status text NOT NULL DEFAULT 'UNASSIGNED' CHECK (assignment_status IN ('UNASSIGNED','QUEUED','ASSIGNED')),
  assigned_agent_id uuid,
  priority integer NOT NULL DEFAULT 0,
  last_sequence bigint NOT NULL DEFAULT 0,
  version bigint NOT NULL DEFAULT 0,
  last_activity_at timestamptz NOT NULL DEFAULT now(),
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_conversation ADD CONSTRAINT fk_chat_conversation_channel_id FOREIGN KEY (tenant_id, channel_id) REFERENCES platform.chat_channel(tenant_id, id);

ALTER TABLE platform.chat_conversation ADD CONSTRAINT fk_chat_conversation_inbox_id FOREIGN KEY (tenant_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, id);

ALTER TABLE platform.chat_conversation ADD CONSTRAINT fk_chat_conversation_contact_id FOREIGN KEY (tenant_id, contact_id) REFERENCES platform.chat_contact(tenant_id, id);

ALTER TABLE platform.chat_conversation ADD CONSTRAINT fk_chat_conversation_assigned_agent_id FOREIGN KEY (tenant_id, assigned_agent_id) REFERENCES platform.chat_agent_profile(tenant_id, id);
