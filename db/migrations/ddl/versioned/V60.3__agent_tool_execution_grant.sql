-- DDL V60.3: agent.tool_execution (grant)
-- Source: platform-aiagent, Phase 4

-- No UPDATE: what a tool did is not rewritten. Rows go only with their run.
GRANT SELECT, INSERT ON agent.tool_execution TO agent_app_rw;
