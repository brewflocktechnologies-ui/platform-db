-- DDL V18.1: chat_queue_entry DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_queue_entry

CREATE TABLE platform.chat_queue_entry (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  queue_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  priority integer NOT NULL DEFAULT 0,
  state text NOT NULL DEFAULT 'WAITING' CHECK (state IN ('WAITING','RESERVED','ASSIGNED','CANCELLED')),
  attempt_count integer NOT NULL DEFAULT 0,
  reserved_until timestamptz,
  enqueued_at timestamptz NOT NULL DEFAULT now(),
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_queue_entry ADD CONSTRAINT fk_chat_queue_entry_queue_id FOREIGN KEY (tenant_id, queue_id) REFERENCES platform.chat_queue(tenant_id, id);

ALTER TABLE platform.chat_queue_entry ADD CONSTRAINT fk_chat_queue_entry_conversation_id FOREIGN KEY (tenant_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, id);
