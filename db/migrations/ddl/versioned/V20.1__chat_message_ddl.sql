-- DDL V20.1: chat_message DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_message

CREATE TABLE platform.chat_message (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  conversation_id uuid NOT NULL,
  sequence_no bigint NOT NULL CHECK (sequence_no > 0),
  client_message_id uuid,
  sender_type text NOT NULL CHECK (sender_type IN ('CUSTOMER','AGENT','SYSTEM')),
  sender_id uuid,
  message_type text NOT NULL DEFAULT 'TEXT' CHECK (message_type IN ('TEXT','IMAGE','FILE','EVENT')),
  visibility text NOT NULL DEFAULT 'PUBLIC' CHECK (visibility IN ('PUBLIC','INTERNAL')),
  content text,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  edited_at timestamptz,
  deleted_at timestamptz,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_message ADD CONSTRAINT fk_chat_message_conversation_id FOREIGN KEY (tenant_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, id);
