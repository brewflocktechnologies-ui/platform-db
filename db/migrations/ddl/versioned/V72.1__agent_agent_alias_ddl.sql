-- DDL V72.1: agent.agent_alias (ddl)
-- Source: platform-aiagent, agent registry (docs/adr/0020 there)

-- A name for one version of an agent. 'production' is the version that answers new messages; moving it
-- back to an earlier version is how a publication is undone.
CREATE TABLE agent.agent_alias (
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  agent_id uuid NOT NULL,
  alias text NOT NULL CHECK (alias ~ '^[a-z][a-z0-9-]{1,30}$'),
  version_id uuid NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by text NOT NULL,
  PRIMARY KEY (tenant_id, agent_id, alias),
  -- An alias names a version of its own agent
  FOREIGN KEY (tenant_id, agent_id, version_id) REFERENCES agent.agent_version (tenant_id, agent_id, id)
);
