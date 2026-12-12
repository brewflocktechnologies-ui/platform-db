-- DDL V21.2: chat_message_receipt indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_message_receipt

CREATE INDEX ix_chat_message_receipt_tenant ON platform.chat_message_receipt(tenant_id);

CREATE UNIQUE INDEX uq_chat_receipt ON platform.chat_message_receipt(tenant_id,message_id,recipient_type,recipient_id);
