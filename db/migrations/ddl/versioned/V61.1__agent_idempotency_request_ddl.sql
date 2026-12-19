-- DDL V61.1: agent.idempotency_request (ddl)
-- Source: platform-aiagent, Phase 4. The shape of platform.idempotency_request (V21), with the tenant.

-- One row per accepted Idempotency-Key and caller: a repeated request finds the run the first one started.
CREATE TABLE agent.idempotency_request (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  idempotency_key text NOT NULL CHECK (length(idempotency_key) BETWEEN 8 AND 128),
  request_hash text NOT NULL,
  resource_id uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, user_id, idempotency_key)
);
