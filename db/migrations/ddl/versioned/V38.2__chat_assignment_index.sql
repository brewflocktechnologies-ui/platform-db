-- DDL V38.2: platform.chat_assignment (index)
-- Source: PRODUCTOPS-17

-- At most one current assignment per conversation; finished ones stay as history.
CREATE UNIQUE INDEX uq_chat_assignment_current ON platform.chat_assignment(tenant_id, conversation_id)
  WHERE status IN ('OFFERED', 'ACTIVE');
-- Offer expiry sweep.
CREATE INDEX ix_chat_assignment_expiry ON platform.chat_assignment(tenant_id, offer_expires_at)
  WHERE status = 'OFFERED';
CREATE INDEX ix_chat_assignment_agent ON platform.chat_assignment(tenant_id, agent_user_id, status);
