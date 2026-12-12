-- DDL V8.2: chat_inbox indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_inbox

CREATE INDEX ix_chat_inbox_tenant ON platform.chat_inbox(tenant_id);
