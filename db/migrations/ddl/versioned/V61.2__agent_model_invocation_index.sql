-- DDL V61.2: agent.model_invocation (index)
-- Source: platform-aiagent, Phase 2

CREATE INDEX model_invocation_run_idx ON agent.model_invocation (tenant_id, run_id);
CREATE INDEX model_invocation_day_idx ON agent.model_invocation (tenant_id, created_at);
