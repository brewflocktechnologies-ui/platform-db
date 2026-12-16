-- DDL V43.7: platform.chat_read_cursor (column)
-- Source: story chat-receipts-typing-alerts (no Plane item yet)

-- How far a participant's client has received the conversation (one tick); a read always counts as delivered.
ALTER TABLE platform.chat_read_cursor
  ADD COLUMN last_delivered_seq bigint NOT NULL DEFAULT 0 CHECK (last_delivered_seq >= 0);
