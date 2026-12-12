-- DDL V12.2: chat_agent_profile indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_agent_profile

CREATE INDEX ix_chat_agent_profile_tenant ON platform.chat_agent_profile(tenant_id);

CREATE UNIQUE INDEX uq_chat_agent_user ON platform.chat_agent_profile(tenant_id,user_id);
