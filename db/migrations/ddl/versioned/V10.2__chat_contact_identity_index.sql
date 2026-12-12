-- DDL V10.2: chat_contact_identity indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_contact_identity

CREATE INDEX ix_chat_contact_identity_tenant ON platform.chat_contact_identity(tenant_id);

CREATE UNIQUE INDEX uq_chat_contact_identity ON platform.chat_contact_identity(tenant_id,identity_kind,identity_hash);
