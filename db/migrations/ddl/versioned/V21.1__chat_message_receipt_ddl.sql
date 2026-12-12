-- DDL V21.1: chat_message_receipt DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_message_receipt

CREATE TABLE platform.chat_message_receipt (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  message_id uuid NOT NULL,
  recipient_type text NOT NULL,
  recipient_id uuid NOT NULL,
  delivered_at timestamptz,
  read_at timestamptz,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_message_receipt ADD CONSTRAINT fk_chat_message_receipt_message_id FOREIGN KEY (tenant_id, message_id) REFERENCES platform.chat_message(tenant_id, id);
