-- DDL V71.1: agent.agent_version (ddl)
-- Source: platform-aiagent, agent registry (docs/adr/0020 there)

-- A published definition of an agent. A row is written once and never changed: a run records the version
-- that answered it, and must find it as it was. digest is the sha256 of the definition.
CREATE TABLE agent.agent_version (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  agent_id uuid NOT NULL,
  version integer NOT NULL CHECK (version > 0),
  definition jsonb NOT NULL,
  digest text NOT NULL CHECK (digest ~ '^[0-9a-f]{64}$'),
  changelog text,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text NOT NULL,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, agent_id, id),
  UNIQUE (tenant_id, agent_id, version),
  FOREIGN KEY (tenant_id, agent_id) REFERENCES agent.agent (tenant_id, id)
);
