-- DDL V13.2: chat_agent_skill indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_agent_skill

CREATE INDEX ix_chat_agent_skill_tenant ON platform.chat_agent_skill(tenant_id);
