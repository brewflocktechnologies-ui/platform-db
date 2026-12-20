-- DDL V51.1: agent.conversation (ddl)
-- Source: platform-aiagent, Phase 1 (docs/adr/0004 there)

-- The AI agent service (AI/platform-aiagent) has its own schema and its own application role: only
-- agent_app, a member of agent_app_rw, reads or writes it. platform_app gets nothing here.
CREATE SCHEMA IF NOT EXISTS agent;

CREATE TABLE agent.conversation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  title text,
  summary text,
  spec_version text,
  status text NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN', 'CLOSED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by text,
  UNIQUE (tenant_id, id)
);
