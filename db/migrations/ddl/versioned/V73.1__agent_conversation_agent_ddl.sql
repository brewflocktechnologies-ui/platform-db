-- DDL V73.1: agent.conversation, agent.run (the agent that answers)
-- Source: platform-aiagent, agent registry (docs/adr/0020 there)

-- A conversation belongs to one agent, chosen when it is created. A run records the version that answers
-- it when it is queued, so a later publication does not change a run that is under way.
-- Both are nullable: without one, the agent the release ships with answers, as before the registry.
ALTER TABLE agent.conversation ADD COLUMN agent_id uuid;
ALTER TABLE agent.conversation
  ADD CONSTRAINT conversation_agent_fk FOREIGN KEY (tenant_id, agent_id) REFERENCES agent.agent (tenant_id, id);

ALTER TABLE agent.run ADD COLUMN agent_version_id uuid;
ALTER TABLE agent.run
  ADD CONSTRAINT run_agent_version_fk FOREIGN KEY (tenant_id, agent_version_id)
  REFERENCES agent.agent_version (tenant_id, id);
