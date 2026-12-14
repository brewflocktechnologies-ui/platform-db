-- DDL V35.2: platform.chat_message (index)
-- Source: PRODUCTOPS-17

-- Idempotent send: a retry with the same client id cannot store a second message.
CREATE UNIQUE INDEX uq_chat_message_client_id ON platform.chat_message(tenant_id, conversation_id, participant_id, client_message_id)
  WHERE client_message_id IS NOT NULL;
