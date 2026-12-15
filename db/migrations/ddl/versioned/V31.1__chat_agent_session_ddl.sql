-- DDL V31.1: platform.chat_agent_session (ddl)
-- Source: PRODUCTOPS-17

CREATE TABLE platform.chat_agent_session (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  user_id uuid NOT NULL,
  client_session_id uuid NOT NULL,
  status text NOT NULL DEFAULT 'CONNECTED' CHECK (status IN ('CONNECTED', 'DISCONNECTED', 'STALE')),
  last_heartbeat_at timestamptz NOT NULL DEFAULT now(),
  lease_expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, user_id, client_session_id),
  FOREIGN KEY (tenant_id, user_id) REFERENCES platform.chat_agent(tenant_id, user_id)
);
