-- DDL V10.1: chat_contact_identity DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_contact_identity

CREATE TABLE platform.chat_contact_identity (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  contact_id uuid NOT NULL,
  identity_kind text NOT NULL,
  identity_hash text NOT NULL,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);

ALTER TABLE platform.chat_contact_identity ADD CONSTRAINT fk_chat_contact_identity_contact_id FOREIGN KEY (tenant_id, contact_id) REFERENCES platform.chat_contact(tenant_id, id);
