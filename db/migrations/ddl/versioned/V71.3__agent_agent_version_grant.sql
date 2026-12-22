-- DDL V71.3: agent.agent_version (grant)
-- Source: platform-aiagent, agent registry

-- Insert and read only: the service cannot change or remove a definition a run was answered with
GRANT SELECT, INSERT ON agent.agent_version TO agent_app_rw;
