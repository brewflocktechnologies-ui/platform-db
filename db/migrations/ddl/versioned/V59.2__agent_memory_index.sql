-- DDL V59.2: agent.memory_episode, agent.memory_fact (index)
-- Source: platform-aiagent, Phase 3

CREATE INDEX memory_episode_user_idx ON agent.memory_episode (tenant_id, user_id, created_at DESC);
-- A person has one current value per key
CREATE UNIQUE INDEX memory_fact_current_idx ON agent.memory_fact (tenant_id, user_id, key)
  WHERE superseded_by IS NULL;
CREATE INDEX memory_fact_superseded_idx ON agent.memory_fact (superseded_by) WHERE superseded_by IS NOT NULL;
