-- DDL V54.1: agent.reservation (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0013 there)

-- A hold made before one attempt of one model call, and what became of it. (run, call_no, attempt) is its
-- idempotency key. balances are the budget_balance rows it holds on, in the order they were taken.
-- ORPHANED: found still held by a later executor, so the provider may have been paid without a record.
CREATE TABLE agent.reservation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  run_id uuid NOT NULL,
  call_no integer NOT NULL,
  attempt integer NOT NULL,
  amount numeric(18, 8) NOT NULL CHECK (amount >= 0),
  balances uuid[] NOT NULL,
  status text NOT NULL DEFAULT 'HELD' CHECK (status IN ('HELD', 'SETTLED', 'ORPHANED', 'REAPED')),
  expires_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  settled_at timestamptz,
  UNIQUE (run_id, call_no, attempt),
  FOREIGN KEY (tenant_id, run_id) REFERENCES agent.run (tenant_id, id) ON DELETE CASCADE
);
