-- DDL V24.2: chat_assignment_attempt indexes
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_assignment_attempt

CREATE INDEX ix_chat_assignment_attempt_tenant ON platform.chat_assignment_attempt(tenant_id);
