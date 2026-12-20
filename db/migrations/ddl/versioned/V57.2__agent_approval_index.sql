-- DDL V57.2: agent.approval (index)
-- Source: platform-aiagent, Phase 2

-- A replayed policy step inserts nothing, while an edit's replacement row is still allowed
CREATE UNIQUE INDEX approval_call_idx ON agent.approval (run_id, tool_call_id) WHERE status <> 'SUPERSEDED';
CREATE INDEX approval_queue_idx ON agent.approval (tenant_id, status, created_at);
