-- DDL V56.1: agent.pending_work (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0006 there)

-- Which tenants have background work, the pattern of platform.chat_pending_work. Readable across tenants
-- while no tenant is set, so it holds ids and times only: never add a column with tenant data.
-- A row is written in the transaction that creates the work and deleted in the one that completes it.
CREATE TABLE agent.pending_work (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  kind text NOT NULL
    CHECK (kind IN ('RECOVER', 'APPROVAL_EXPIRY', 'RESERVATION_REAP', 'RETENTION')),
  ref_id uuid NOT NULL,
  due_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (kind, ref_id)
);
