-- DDL V11.1: chat_visitor_session DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_visitor_session

CREATE TABLE platform.chat_visitor_session (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  contact_id uuid NOT NULL,
  channel_id uuid NOT NULL,
  token_hash text NOT NULL,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_visitor_session ADD CONSTRAINT fk_chat_visitor_session_contact_id FOREIGN KEY (tenant_id, contact_id) REFERENCES platform.chat_contact(tenant_id, id);

ALTER TABLE platform.chat_visitor_session ADD CONSTRAINT fk_chat_visitor_session_channel_id FOREIGN KEY (tenant_id, channel_id) REFERENCES platform.chat_channel(tenant_id, id);
