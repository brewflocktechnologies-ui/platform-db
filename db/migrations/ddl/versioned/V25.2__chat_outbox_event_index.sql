-- DDL V25.2: chat_outbox_event indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_outbox_event

CREATE INDEX ix_chat_outbox_event_tenant ON platform.chat_outbox_event(tenant_id);

CREATE INDEX ix_chat_outbox_pending ON platform.chat_outbox_event(next_attempt_at,created_at) WHERE published_at IS NULL;
