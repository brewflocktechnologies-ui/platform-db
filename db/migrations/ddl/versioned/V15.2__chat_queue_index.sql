-- DDL V15.2: chat_queue indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_queue

CREATE INDEX ix_chat_queue_tenant ON platform.chat_queue(tenant_id);
