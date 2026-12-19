-- DDL V46.1: platform.design_system_version (ddl)
-- Source: studio-postgres-port-plan.md, Phase 1

-- A published version, immutable: the grant has no UPDATE. The artifacts are kept as the exact compiled text
-- (ETags and immutable caching depend on the bytes); input is what the compiler replays for a recompile.
CREATE TABLE platform.design_system_version (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  design_system_id uuid NOT NULL,
  version text NOT NULL CHECK (length(version) <= 64 AND version ~ '^[0-9A-Za-z][0-9A-Za-z.+-]*$'),
  canonical_version text NOT NULL CHECK (length(canonical_version) <= 64 AND canonical_version ~ '^[0-9A-Za-z][0-9A-Za-z.+-]*$'),
  reason text NOT NULL CHECK (reason IN ('PUBLISH', 'RECOMPILE')),
  label text NOT NULL CHECK (length(label) <= 80),
  extends_system text CHECK (extends_system IS NULL OR length(extends_system) <= 64),
  input text NOT NULL CHECK (input IS JSON OBJECT AND octet_length(input) <= 262144),
  tokens_css text NOT NULL CHECK (octet_length(tokens_css) <= 1048576),
  tokens_json text NOT NULL CHECK (tokens_json IS JSON AND octet_length(tokens_json) <= 1048576),
  manifest_json text NOT NULL CHECK (manifest_json IS JSON OBJECT AND octet_length(manifest_json) <= 1048576),
  published_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  comments text,
  UNIQUE (tenant_id, design_system_id, version),
  FOREIGN KEY (tenant_id, design_system_id) REFERENCES platform.design_system(tenant_id, id)
);

-- The pointer to the current version lives on design_system; it can only be added once this table exists.
ALTER TABLE platform.design_system
  ADD CONSTRAINT fk_design_system_current_version
  FOREIGN KEY (tenant_id, id, current_version)
  REFERENCES platform.design_system_version(tenant_id, design_system_id, version);
