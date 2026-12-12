-- DDL V14.2: chat_inbox_agent indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_inbox_agent

CREATE INDEX ix_chat_inbox_agent_tenant ON platform.chat_inbox_agent(tenant_id);

CREATE UNIQUE INDEX uq_chat_inbox_agent ON platform.chat_inbox_agent(tenant_id,inbox_id,agent_id);
