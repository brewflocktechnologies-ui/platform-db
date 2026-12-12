-- DDL V26.1: chat_event_consumer_checkpoint DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_event_consumer_checkpoint

CREATE TABLE platform.chat_event_consumer_checkpoint (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  consumer_name text NOT NULL,
  event_id uuid NOT NULL,
  processed_at timestamptz NOT NULL DEFAULT now(),
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);
