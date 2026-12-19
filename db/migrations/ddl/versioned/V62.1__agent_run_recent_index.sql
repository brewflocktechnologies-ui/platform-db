-- DDL V62.1: agent.run (index)
-- Source: platform-aiagent, Phase 4

-- The rate limit counts a tenant's runs of the last minute before it starts another
CREATE INDEX run_recent_idx ON agent.run (tenant_id, created_at DESC);
