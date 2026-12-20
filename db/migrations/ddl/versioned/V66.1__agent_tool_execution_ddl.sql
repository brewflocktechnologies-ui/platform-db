-- DDL V66.1: agent.tool_execution (ddl)
-- Source: platform-aiagent, Phase 4 (docs/adr/0011 there)

-- One row per tool call that changed something, with the result the model was given. It is written in the
-- transaction of the change itself, so a step that runs again finds the row and changes nothing twice.
CREATE TABLE agent.tool_execution (
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  run_id uuid NOT NULL,
  tool_call_id text NOT NULL,
  tool text NOT NULL,
  result text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (run_id, tool_call_id),
  FOREIGN KEY (tenant_id, run_id) REFERENCES agent.run (tenant_id, id) ON DELETE CASCADE
);
