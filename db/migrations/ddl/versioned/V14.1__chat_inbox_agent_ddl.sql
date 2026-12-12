-- DDL V14.1: chat_inbox_agent DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_inbox_agent

CREATE TABLE platform.chat_inbox_agent (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  inbox_id uuid NOT NULL,
  agent_id uuid NOT NULL,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_inbox_agent ADD CONSTRAINT fk_chat_inbox_agent_inbox_id FOREIGN KEY (tenant_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, id);

ALTER TABLE platform.chat_inbox_agent ADD CONSTRAINT fk_chat_inbox_agent_agent_id FOREIGN KEY (tenant_id, agent_id) REFERENCES platform.chat_agent_profile(tenant_id, id);
