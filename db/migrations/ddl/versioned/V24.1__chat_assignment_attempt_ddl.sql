-- DDL V24.1: chat_assignment_attempt DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_assignment_attempt

CREATE TABLE platform.chat_assignment_attempt (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  conversation_id uuid NOT NULL,
  queue_id uuid NOT NULL,
  outcome text NOT NULL,
  reason text,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_assignment_attempt ADD CONSTRAINT fk_chat_assignment_attempt_conversation_id FOREIGN KEY (tenant_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, id);

ALTER TABLE platform.chat_assignment_attempt ADD CONSTRAINT fk_chat_assignment_attempt_queue_id FOREIGN KEY (tenant_id, queue_id) REFERENCES platform.chat_queue(tenant_id, id);
