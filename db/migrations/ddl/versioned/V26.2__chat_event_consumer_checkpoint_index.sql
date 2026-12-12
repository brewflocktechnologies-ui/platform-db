-- DDL V26.2: chat_event_consumer_checkpoint indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_event_consumer_checkpoint

CREATE INDEX ix_chat_event_consumer_checkpoint_tenant ON platform.chat_event_consumer_checkpoint(tenant_id);

CREATE UNIQUE INDEX uq_chat_consumer_event ON platform.chat_event_consumer_checkpoint(tenant_id,consumer_name,event_id);
