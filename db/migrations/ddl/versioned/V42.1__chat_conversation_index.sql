-- DDL V42.1: platform.chat_conversation (index, added after V40)
-- Plane: PRODUCTOPS-17
-- The anonymous open limit counts a workspace's conversations of the last window.

CREATE INDEX ix_chat_conversation_workspace_created ON platform.chat_conversation(tenant_id, workspace_id, created_at);
