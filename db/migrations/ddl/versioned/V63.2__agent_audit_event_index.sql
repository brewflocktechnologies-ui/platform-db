-- DDL V63.2: agent.audit_event (index)
-- Source: platform-aiagent, Phase 4

CREATE INDEX audit_event_recent_idx ON agent.audit_event (tenant_id, created_at DESC);
