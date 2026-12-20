-- DDL V56.2: agent.pending_work (index)
-- Source: platform-aiagent, Phase 2

CREATE INDEX pending_work_due_idx ON agent.pending_work (due_at);
