-- DDL V31.2: platform.chat_agent_session (index)
-- Source: PRODUCTOPS-17

-- Presence sweep: only connected sessions can expire.
CREATE INDEX ix_chat_agent_session_lease ON platform.chat_agent_session(tenant_id, lease_expires_at)
  WHERE status = 'CONNECTED';
