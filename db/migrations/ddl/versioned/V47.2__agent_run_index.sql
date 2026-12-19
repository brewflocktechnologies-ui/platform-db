-- DDL V47.2: agent.run (index)
-- Source: platform-aiagent, Phase 2

-- A conversation has at most one run that has not ended
CREATE UNIQUE INDEX run_one_active_idx ON agent.run (tenant_id, conversation_id)
  WHERE status IN ('QUEUED', 'RUNNING', 'WAITING_APPROVAL', 'RESUMING');
CREATE INDEX run_conversation_idx ON agent.run (tenant_id, conversation_id, created_at DESC);
