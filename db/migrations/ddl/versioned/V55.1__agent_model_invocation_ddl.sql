-- DDL V55.1: agent.model_invocation (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0013 there)

-- One row per attempt at a model call: what was asked of which model, what it used and what that cost.
-- Token columns are exclusive buckets: input_tokens does not include the cache columns.
-- It outlives its run's conversation only as long as the run does (cascade); cost reports read it.
CREATE TABLE agent.model_invocation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  run_id uuid NOT NULL,
  reservation_id uuid NOT NULL REFERENCES agent.reservation(id) ON DELETE CASCADE,
  node text NOT NULL,
  model text NOT NULL,
  status text NOT NULL CHECK (status IN ('OK', 'FAILED', 'USAGE_MISSING', 'USAGE_UNKNOWN')),
  input_tokens integer NOT NULL DEFAULT 0,
  output_tokens integer NOT NULL DEFAULT 0,
  cache_read_tokens integer NOT NULL DEFAULT 0,
  cache_write_tokens integer NOT NULL DEFAULT 0,
  cost numeric(18, 8) NOT NULL DEFAULT 0,
  price_version text NOT NULL,
  latency_ms integer,
  error text,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (tenant_id, run_id) REFERENCES agent.run (tenant_id, id) ON DELETE CASCADE
);
