-- DDL V61.3: agent.idempotency_request (grant)
-- Source: platform-aiagent, Phase 4

-- DELETE: keys older than a day are removed by the service's housekeeping
GRANT SELECT, INSERT, DELETE ON agent.idempotency_request TO agent_app_rw;
