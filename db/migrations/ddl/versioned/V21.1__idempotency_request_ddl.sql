-- DDL V21.1: platform.idempotency_request (ddl)
-- Source: PRODUCTOPS-11

-- One row per accepted Idempotency-Key and caller: a repeated request finds what the first one created.
CREATE TABLE platform.idempotency_request (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  idempotency_key text NOT NULL CHECK (length(idempotency_key) BETWEEN 8 AND 128),
  request_hash text NOT NULL,
  resource_id uuid NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (user_id, idempotency_key)
);
