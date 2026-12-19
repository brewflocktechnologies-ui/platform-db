-- DDL V47.1: agent.run (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0006 there)

-- One execution of the agent for one message. Its id is also the checkpoint thread id.
-- epoch, owner_instance and lease_expires_at make one executor per run: a claim raises the epoch, and every
-- write an executor makes first checks that the epoch is still its own.
CREATE TABLE agent.run (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  conversation_id uuid NOT NULL,
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  kind text NOT NULL DEFAULT 'TURN' CHECK (kind IN ('TURN', 'CLOSE')),
  status text NOT NULL DEFAULT 'QUEUED'
    CHECK (status IN ('QUEUED', 'RUNNING', 'WAITING_APPROVAL', 'RESUMING', 'COMPLETED', 'FAILED', 'CANCELLED')),
  reason text,
  versions jsonb NOT NULL DEFAULT '{}',
  counters jsonb NOT NULL DEFAULT '{}',
  epoch integer NOT NULL DEFAULT 0,
  owner_instance text,
  lease_expires_at timestamptz,
  cancel_requested boolean NOT NULL DEFAULT false,
  executing_ms bigint NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  finished_at timestamptz,
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, conversation_id) REFERENCES agent.conversation (tenant_id, id) ON DELETE CASCADE,
  -- A run that waits or has ended holds no lease
  CHECK (status IN ('QUEUED', 'RUNNING', 'RESUMING') OR (owner_instance IS NULL AND lease_expires_at IS NULL))
);
