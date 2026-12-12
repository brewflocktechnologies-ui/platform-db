-- DDL V22.2: chat_attachment indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_attachment

CREATE INDEX ix_chat_attachment_tenant ON platform.chat_attachment(tenant_id);
