-- DDL V45.1: platform.design_system (ddl)
-- Source: studio-postgres-port-plan.md, Phase 1 (work item key to be added)

-- One row per design system: a tenant's default (acme) or a variant (acme--dark). Holds the draft and the pointer to
-- the current published version. draft_input is the StudioInput kept as exact text: jsonb would reorder its keys.
-- Removal is soft (deleted_at): the application role may never DELETE. The slug stays reserved, because published
-- manifests and caches name it; creating the same id again restores the row.
-- system_id must start with the tenant's tenant_key; a CHECK cannot read another table, so the service enforces it.
CREATE TABLE platform.design_system (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  system_id text NOT NULL UNIQUE
    CHECK (length(system_id) <= 64 AND system_id ~ '^[a-z0-9]+(-[a-z0-9]+)*(--[a-z0-9]+(-[a-z0-9]+)*)?$'),
  is_default boolean NOT NULL,
  label text CHECK (label IS NULL OR length(label) <= 80),
  draft_input text CHECK (draft_input IS NULL OR (draft_input IS JSON OBJECT AND octet_length(draft_input) <= 262144)),
  draft_updated_at timestamptz,
  widget jsonb CHECK (widget IS NULL OR (jsonb_typeof(widget) = 'object' AND octet_length(widget::text) <= 32768)),
  current_version text,
  deleted_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, id),
  UNIQUE (tenant_id, system_id),
  CHECK (is_default = (position('--' in system_id) = 0))
);
