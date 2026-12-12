-- DDL V16.1: chat_routing_policy DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_routing_policy

CREATE TABLE platform.chat_routing_policy (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  queue_id uuid NOT NULL,
  settings jsonb NOT NULL DEFAULT '{}'::jsonb,
  version integer NOT NULL DEFAULT 1,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_routing_policy ADD CONSTRAINT fk_chat_routing_policy_queue_id FOREIGN KEY (tenant_id, queue_id) REFERENCES platform.chat_queue(tenant_id, id);
