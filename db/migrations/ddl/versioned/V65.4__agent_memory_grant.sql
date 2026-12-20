-- DDL V65.4: agent.memory_episode, agent.memory_fact (grant)
-- Source: platform-aiagent, Phase 3

-- DELETE: a person can erase their own memory, a tenant's administrator a person's
GRANT SELECT, INSERT, UPDATE, DELETE ON agent.memory_episode TO agent_app_rw;
GRANT SELECT, INSERT, UPDATE, DELETE ON agent.memory_fact TO agent_app_rw;
