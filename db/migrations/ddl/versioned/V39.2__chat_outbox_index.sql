-- DDL V39.2: platform.chat_outbox (index)
-- Source: PRODUCTOPS-17

-- Due events, including PROCESSING ones whose lease may have run out.
CREATE INDEX ix_chat_outbox_due ON platform.chat_outbox(tenant_id, next_attempt_at, created_at)
  WHERE status IN ('PENDING', 'PROCESSING');
