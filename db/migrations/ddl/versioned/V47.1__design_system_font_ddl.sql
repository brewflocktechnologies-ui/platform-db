-- DDL V47.1: platform.design_system_font (ddl)
-- Source: studio-postgres-port-plan.md, Phase 1

-- One row per font file of a tenant. published_at is NULL while the file is only in a draft, set once published (public).
-- Removal is soft (deleted_at); uploading the same bytes again restores the row. The quota (10 files, 10 MB per tenant) is checked by the service under the tenant lock.
CREATE TABLE platform.design_system_font (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  sha256 text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
  size_bytes integer NOT NULL CHECK (size_bytes BETWEEN 1 AND 2097152),
  data bytea NOT NULL,
  published_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  comments text,
  UNIQUE (tenant_id, sha256),
  CHECK (octet_length(data) = size_bytes)
);
