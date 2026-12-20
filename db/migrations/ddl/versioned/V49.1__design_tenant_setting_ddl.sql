-- DDL V49.1: platform.design_tenant_setting (ddl)
-- Source: studio-postgres-port-plan.md, Phase 1

-- No row, or widget_saved = false: the Studio never saved widget settings, so /embed/config answers null and a
-- hand-written snippet keeps working. true: the saved (or reset, {}) per-system settings are the answer.
CREATE TABLE platform.design_tenant_setting (
  tenant_id uuid PRIMARY KEY REFERENCES platform.tenant(id),
  widget_saved boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text
);
