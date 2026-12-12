-- DDL V23.2: chat_conversation_event indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_conversation_event

CREATE INDEX ix_chat_conversation_event_tenant ON platform.chat_conversation_event(tenant_id);
