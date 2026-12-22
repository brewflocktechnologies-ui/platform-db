-- DDL V70.3: agent.agent (grant)
-- Source: platform-aiagent, agent registry

-- No DELETE: an agent is archived
GRANT SELECT, INSERT, UPDATE ON agent.agent TO agent_app_rw;
