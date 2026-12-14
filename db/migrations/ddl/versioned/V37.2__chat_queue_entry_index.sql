-- DDL V37.2: platform.chat_queue_entry (index)
-- Source: PRODUCTOPS-17

-- At most one current queue entry per conversation; finished entries stay as history.
CREATE UNIQUE INDEX uq_chat_queue_entry_current ON platform.chat_queue_entry(tenant_id, conversation_id)
  WHERE status IN ('WAITING', 'OFFERED');
-- Dispatch order within an inbox.
CREATE INDEX ix_chat_queue_entry_dispatch ON platform.chat_queue_entry(tenant_id, inbox_id, queued_at, id)
  WHERE status = 'WAITING';
