-- DDL V62.1: agent.budget (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0013 there)

-- Limits in US dollars per UTC day, where they differ from the service's defaults.
-- scope TENANT: the whole tenant (key is NULL). scope USER: every person of the tenant (key NULL) or one
-- person (key = platform_user id), the more specific row winning.
-- hard_limit refuses a model call; soft_limit only warns.
CREATE TABLE agent.budget (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  scope text NOT NULL CHECK (scope IN ('TENANT', 'USER')),
  key uuid,
  soft_limit numeric(18, 8) CHECK (soft_limit >= 0),
  hard_limit numeric(18, 8) NOT NULL CHECK (hard_limit >= 0),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by text NOT NULL,
  CHECK (scope = 'USER' OR key IS NULL),
  CHECK (soft_limit IS NULL OR soft_limit <= hard_limit),
  UNIQUE NULLS NOT DISTINCT (tenant_id, scope, key)
);
