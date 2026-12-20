-- DDL V54.1: agent.message (ddl)
-- Source: platform-aiagent, Phase 2

-- What a conversation remembers between runs. seq orders the messages of a conversation.
CREATE TABLE agent.message (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  conversation_id uuid NOT NULL,
  run_id uuid NOT NULL,
  seq bigint GENERATED ALWAYS AS IDENTITY,
  role text NOT NULL CHECK (role IN ('USER', 'ASSISTANT')),
  content text NOT NULL,
  sources jsonb NOT NULL DEFAULT '[]',
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (tenant_id, id),
  -- A run has one message of each role: a replayed final step cannot add a second answer
  UNIQUE (run_id, role),
  FOREIGN KEY (tenant_id, conversation_id) REFERENCES agent.conversation (tenant_id, id) ON DELETE CASCADE,
  FOREIGN KEY (tenant_id, run_id) REFERENCES agent.run (tenant_id, id) ON DELETE CASCADE
);
