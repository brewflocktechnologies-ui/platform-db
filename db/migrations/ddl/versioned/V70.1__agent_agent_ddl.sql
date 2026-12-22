-- DDL V70.1: agent.agent (ddl)
-- Source: platform-aiagent, agent registry (docs/adr/0020 there)

-- An agent of a tenant: what answers a conversation. Its definition (instructions, tools, limits, model
-- profile) is edited in `draft` and takes effect only when published as a row of agent.agent_version.
-- The agent a release ships with is not a row: a conversation without an agent is answered by it.
-- An agent is never deleted, only archived: runs and conversations point at it.
CREATE TABLE agent.agent (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  slug text NOT NULL CHECK (slug ~ '^[a-z][a-z0-9-]{1,62}$'),
  name text NOT NULL CHECK (length(name) BETWEEN 1 AND 200),
  description text,
  status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'ARCHIVED')),
  parent_agent_id uuid,
  draft jsonb,
  draft_updated_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by text,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, slug),
  -- An agent is cloned from an agent of its own tenant
  FOREIGN KEY (tenant_id, parent_agent_id) REFERENCES agent.agent (tenant_id, id)
);
