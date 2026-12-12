-- DDL V19.2: chat_conversation_assignment indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_conversation_assignment

CREATE INDEX ix_chat_conversation_assignment_tenant ON platform.chat_conversation_assignment(tenant_id);

CREATE UNIQUE INDEX uq_chat_active_assignment ON platform.chat_conversation_assignment(tenant_id, conversation_id) WHERE ended_at IS NULL;
