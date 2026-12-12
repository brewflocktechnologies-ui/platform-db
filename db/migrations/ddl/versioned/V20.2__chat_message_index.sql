-- DDL V20.2: chat_message indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_message

CREATE INDEX ix_chat_message_tenant ON platform.chat_message(tenant_id);

CREATE UNIQUE INDEX uq_chat_message_sequence ON platform.chat_message(tenant_id, conversation_id, sequence_no);

CREATE UNIQUE INDEX uq_chat_message_idempotency ON platform.chat_message(tenant_id, conversation_id, client_message_id) WHERE client_message_id IS NOT NULL;

CREATE INDEX ix_chat_message_history ON platform.chat_message(tenant_id,conversation_id,sequence_no DESC);
