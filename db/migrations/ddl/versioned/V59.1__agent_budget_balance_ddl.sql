-- DDL V59.1: agent.budget_balance (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0013 there)

-- What a scope has spent and has on hold in one period, in US dollars. A reservation is one conditional
-- UPDATE on these rows (spent + reserved + amount <= limit), so the limit holds across instances.
-- period_start is the first day of the period; a scope without a period (a run) uses 'epoch'.
CREATE TABLE agent.budget_balance (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  scope text NOT NULL CHECK (scope IN ('RUN', 'CONVERSATION', 'USER', 'TENANT')),
  key uuid NOT NULL,
  period_start date NOT NULL,
  spent numeric(18, 8) NOT NULL DEFAULT 0 CHECK (spent >= 0),
  reserved numeric(18, 8) NOT NULL DEFAULT 0 CHECK (reserved >= 0),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, scope, key, period_start)
);
