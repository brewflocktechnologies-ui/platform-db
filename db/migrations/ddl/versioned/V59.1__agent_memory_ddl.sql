-- DDL V59.1: agent.memory_episode, agent.memory_fact (ddl)
-- Source: platform-aiagent, Phase 3 (docs/adr/0015 there)

-- What the agent remembers about one person across conversations. Both tables belong to a person of a
-- tenant: every read and delete names tenant and user.

-- One summary per closed conversation. Erasing the conversation erases its episode.
CREATE TABLE agent.memory_episode (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  conversation_id uuid NOT NULL UNIQUE,
  summary text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  FOREIGN KEY (tenant_id, conversation_id) REFERENCES agent.conversation (tenant_id, id) ON DELETE CASCADE
);

-- A fact about a person: key and value, where it came from, and its versions. A new value for a key is a
-- new row; the row it replaces points to it through superseded_by and is no longer read.
CREATE TABLE agent.memory_fact (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  key text NOT NULL CHECK (key ~ '^[a-z0-9_.]{1,64}$'),
  value text NOT NULL CHECK (length(value) <= 500),
  source_message_id uuid,
  confidence numeric(3, 2) NOT NULL DEFAULT 1 CHECK (confidence BETWEEN 0 AND 1),
  sensitivity text NOT NULL DEFAULT 'NORMAL' CHECK (sensitivity IN ('NORMAL', 'SENSITIVE')),
  version integer NOT NULL DEFAULT 1,
  superseded_by uuid REFERENCES agent.memory_fact(id),
  valid_from timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text NOT NULL
);
