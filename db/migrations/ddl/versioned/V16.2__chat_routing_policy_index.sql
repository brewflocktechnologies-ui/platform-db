-- DDL V16.2: chat_routing_policy indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_routing_policy

CREATE INDEX ix_chat_routing_policy_tenant ON platform.chat_routing_policy(tenant_id);
