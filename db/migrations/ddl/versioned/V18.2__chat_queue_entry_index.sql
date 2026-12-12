-- DDL V18.2: chat_queue_entry indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_queue_entry

CREATE INDEX ix_chat_queue_entry_tenant ON platform.chat_queue_entry(tenant_id);

CREATE UNIQUE INDEX uq_chat_active_queue_entry ON platform.chat_queue_entry(tenant_id, conversation_id) WHERE state IN ('WAITING','RESERVED');

CREATE INDEX ix_chat_queue_claim ON platform.chat_queue_entry(tenant_id,queue_id,priority DESC,enqueued_at) WHERE state='WAITING';
