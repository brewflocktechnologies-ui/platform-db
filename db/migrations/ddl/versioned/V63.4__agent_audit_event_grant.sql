-- DDL V63.4: agent.audit_event (grant)
-- Source: platform-aiagent, Phase 4

-- Insert and read only: the service cannot change or remove what it recorded
GRANT SELECT, INSERT ON agent.audit_event TO agent_app_rw;
