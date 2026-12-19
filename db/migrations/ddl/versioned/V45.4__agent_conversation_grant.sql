-- DDL V45.4: agent.conversation (grant)
-- Source: platform-aiagent, Phase 1

-- Created here as well as in roles.sql, because migrations run first on an empty database
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'agent_app_rw') THEN
    CREATE ROLE agent_app_rw NOLOGIN NOBYPASSRLS;
  END IF;
END
$$;

GRANT USAGE ON SCHEMA agent TO agent_app_rw;
-- DELETE: erasing a conversation is a requirement of the agent (its ADR-0004)
GRANT SELECT, INSERT, UPDATE, DELETE ON agent.conversation TO agent_app_rw;
