-- DDL V73.2: agent.conversation, agent.run (index)
-- Source: platform-aiagent, agent registry

-- The conversations of an agent, and the runs a version answered
CREATE INDEX conversation_agent_idx ON agent.conversation (tenant_id, agent_id) WHERE agent_id IS NOT NULL;
CREATE INDEX run_agent_version_idx ON agent.run (tenant_id, agent_version_id) WHERE agent_version_id IS NOT NULL;
