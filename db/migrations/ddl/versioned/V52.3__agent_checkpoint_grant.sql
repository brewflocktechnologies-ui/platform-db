-- DDL V52.3: agent_checkpoint (grant)
-- Source: platform-aiagent, Phase 2

GRANT USAGE ON SCHEMA agent_checkpoint TO agent_app_rw;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA agent_checkpoint TO agent_app_rw;
