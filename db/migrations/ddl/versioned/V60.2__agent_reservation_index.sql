-- DDL V60.2: agent.reservation (index)
-- Source: platform-aiagent, Phase 2

CREATE INDEX reservation_held_idx ON agent.reservation (tenant_id, run_id) WHERE status = 'HELD';
