-- DDL V19.1: chat_conversation_assignment DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_conversation_assignment

CREATE TABLE platform.chat_conversation_assignment (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  conversation_id uuid NOT NULL,
  agent_id uuid NOT NULL,
  assigned_by uuid,
  assigned_at timestamptz NOT NULL DEFAULT now(),
  ended_at timestamptz,
  reason text,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_conversation_assignment ADD CONSTRAINT fk_chat_conversation_assignment_conversation_id FOREIGN KEY (tenant_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, id);

ALTER TABLE platform.chat_conversation_assignment ADD CONSTRAINT fk_chat_conversation_assignment_agent_id FOREIGN KEY (tenant_id, agent_id) REFERENCES platform.chat_agent_profile(tenant_id, id);
