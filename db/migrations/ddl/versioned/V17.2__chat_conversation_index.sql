-- DDL V17.2: chat_conversation indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_conversation

CREATE INDEX ix_chat_conversation_tenant ON platform.chat_conversation(tenant_id);

CREATE INDEX ix_chat_conversation_inbox ON platform.chat_conversation(tenant_id,inbox_id,status,last_activity_at DESC);
