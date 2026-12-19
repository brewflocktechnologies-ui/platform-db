-- DDL V45.2: agent.conversation (index)
-- Source: platform-aiagent, Phase 1

-- A person's conversations, newest first
CREATE INDEX conversation_owner_idx ON agent.conversation (tenant_id, user_id, created_at DESC);
