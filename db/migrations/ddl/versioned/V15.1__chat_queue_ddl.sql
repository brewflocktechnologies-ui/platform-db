-- DDL V15.1: chat_queue DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_queue

CREATE TABLE platform.chat_queue (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  inbox_id uuid NOT NULL,
  name text NOT NULL,
  strategy text NOT NULL DEFAULT 'LEAST_ACTIVE' CHECK (strategy IN ('MANUAL','ROUND_ROBIN','LEAST_ACTIVE')),
  enabled boolean NOT NULL DEFAULT true,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_queue ADD CONSTRAINT fk_chat_queue_inbox_id FOREIGN KEY (tenant_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, id);
