-- DDL V33.2: platform.chat_conversation (index)
-- Source: PRODUCTOPS-17

-- Conversation lists, newest activity first.
CREATE INDEX ix_chat_conversation_inbox ON platform.chat_conversation(tenant_id, inbox_id, lifecycle, last_message_at DESC, id DESC);
CREATE INDEX ix_chat_conversation_contact ON platform.chat_conversation(tenant_id, contact_id, last_message_at DESC, id DESC);
