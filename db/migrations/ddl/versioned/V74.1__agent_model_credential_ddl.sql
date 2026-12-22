-- DDL V74.1: agent.model_credential (ddl)
-- Source: platform-aiagent, a tenant's own provider key (docs/adr/0024 there)

-- That a tenant has given its own key for a model provider, and who did. The key itself is never here:
-- it is kept by the model gateway, the only component that holds provider keys. `key_hint` is its last
-- four characters, so that a person can tell which key is in use.
CREATE TABLE agent.model_credential (
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  provider text NOT NULL CHECK (provider IN ('anthropic', 'gemini')),
  key_hint text NOT NULL CHECK (length(key_hint) <= 4),
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text NOT NULL,
  PRIMARY KEY (tenant_id, provider)
);
