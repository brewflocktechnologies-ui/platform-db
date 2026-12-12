-- DDL V8.1: chat_inbox DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_inbox

CREATE TABLE platform.chat_inbox (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  workspace_id uuid NOT NULL,
  channel_id uuid,
  name text NOT NULL,
  enabled boolean NOT NULL DEFAULT true,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_inbox ADD CONSTRAINT fk_chat_inbox_channel_id FOREIGN KEY (tenant_id, channel_id) REFERENCES platform.chat_channel(tenant_id, id);
