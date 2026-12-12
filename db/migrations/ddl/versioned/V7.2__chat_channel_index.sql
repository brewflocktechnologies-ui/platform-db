-- DDL V7.2: chat_channel indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant)

CREATE INDEX ix_chat_channel_tenant ON platform.chat_channel(tenant_id);
