-- DDL V12.1: chat_agent_profile DDL (table, foreign keys)
-- Stream: DDL
-- Requires: DDL V1.1 (platform.tenant); chat tables created before chat_agent_profile

CREATE TABLE platform.chat_agent_profile (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  user_id uuid NOT NULL,
  max_active integer NOT NULL DEFAULT 5 CHECK (max_active >= 0),
  active_count integer NOT NULL DEFAULT 0 CHECK (active_count >= 0),
  availability text NOT NULL DEFAULT 'OFFLINE' CHECK (availability IN ('ONLINE','AWAY','BUSY','OFFLINE')),
  version bigint NOT NULL DEFAULT 0,
  created_by varchar(255) NOT NULL,
  updated_by varchar(255) NOT NULL,
  comments text,
  UNIQUE (tenant_id, id)
);
