-- DDL V9.2: chat_contact indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_contact

CREATE INDEX ix_chat_contact_tenant ON platform.chat_contact(tenant_id);
