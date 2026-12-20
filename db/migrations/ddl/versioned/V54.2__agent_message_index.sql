-- DDL V54.2: agent.message (index)
-- Source: platform-aiagent, Phase 2

CREATE INDEX message_conversation_idx ON agent.message (tenant_id, conversation_id, seq);
