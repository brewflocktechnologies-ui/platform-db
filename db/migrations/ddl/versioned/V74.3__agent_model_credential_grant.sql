-- DDL V74.3: agent.model_credential (grant)
-- Source: platform-aiagent, a tenant's own provider key

-- DELETE: a tenant takes its key back. What was done stays in agent.audit_event.
GRANT SELECT, INSERT, UPDATE, DELETE ON agent.model_credential TO agent_app_rw;
