-- DDL V49.1: agent.run_event (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0007 there)

-- Everything a run emits, read by the event stream. id is the stream's event id: one writer per
-- conversation (the executor holding the run's lease), so ids are in emission order.
CREATE TABLE agent.run_event (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  conversation_id uuid NOT NULL,
  run_id uuid NOT NULL,
  type text NOT NULL,
  payload jsonb NOT NULL DEFAULT '{}',
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (tenant_id, run_id) REFERENCES agent.run (tenant_id, id) ON DELETE CASCADE
);
