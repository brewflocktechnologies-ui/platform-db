-- DDL V34.2: platform.chat_participant (index)
-- Source: PRODUCTOPS-17

-- One row per person and conversation, also after leaving: rejoining clears left_at.
CREATE UNIQUE INDEX uq_chat_participant_user ON platform.chat_participant(tenant_id, conversation_id, user_id)
  WHERE user_id IS NOT NULL;
CREATE UNIQUE INDEX uq_chat_participant_contact ON platform.chat_participant(tenant_id, conversation_id, contact_id)
  WHERE contact_id IS NOT NULL;
