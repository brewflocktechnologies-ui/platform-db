-- DDL V55.2: agent.run_event (index)
-- Source: platform-aiagent, Phase 2

CREATE INDEX run_event_stream_idx ON agent.run_event (tenant_id, conversation_id, id);
CREATE INDEX run_event_run_idx ON agent.run_event (tenant_id, run_id);
