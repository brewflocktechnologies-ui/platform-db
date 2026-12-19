-- DDL V51.1: agent.approval (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0011 there)

-- A human decision bound to one exact tool call. action_hash covers tool, arguments, tenant, conversation,
-- run and tool-call id. An edit adds a row and marks the original SUPERSEDED.
CREATE TABLE agent.approval (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  conversation_id uuid NOT NULL,
  run_id uuid NOT NULL,
  tool_call_id text NOT NULL,
  tool text NOT NULL,
  arguments jsonb NOT NULL,
  action_hash text NOT NULL,
  mode text NOT NULL CHECK (mode IN ('USER_CONFIRM', 'STAFF_APPROVAL')),
  requester_id uuid NOT NULL REFERENCES platform.platform_user(id),
  status text NOT NULL DEFAULT 'PENDING'
    CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'EXPIRED', 'SUPERSEDED', 'CANCELLED')),
  reviewer_id uuid REFERENCES platform.platform_user(id),
  decided_at timestamptz,
  expires_at timestamptz NOT NULL,
  consumed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, run_id) REFERENCES agent.run (tenant_id, id) ON DELETE CASCADE
);
