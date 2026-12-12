-- DDL V11.2: chat_visitor_session indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_visitor_session

CREATE INDEX ix_chat_visitor_session_tenant ON platform.chat_visitor_session(tenant_id);
