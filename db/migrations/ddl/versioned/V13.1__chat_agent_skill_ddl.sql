-- DDL V13.1: chat_agent_skill DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_agent_skill

CREATE TABLE platform.chat_agent_skill (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  agent_id uuid NOT NULL,
  skill_code text NOT NULL,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_agent_skill ADD CONSTRAINT fk_chat_agent_skill_agent_id FOREIGN KEY (tenant_id, agent_id) REFERENCES platform.chat_agent_profile(tenant_id, id);
