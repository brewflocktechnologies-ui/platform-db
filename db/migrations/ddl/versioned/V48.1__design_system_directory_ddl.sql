-- DDL V48.1: platform.design_system_directory (ddl)
-- Source: studio-postgres-port-plan.md, Phase 1

-- Public lookup: turns a design-system slug into its tenant before any tenant is known (the public routes carry no
-- token). Ids and one flag only: never add a column that holds tenant data. Core writes it in the same transaction
-- as design_system; removing a system sets published = false (rows are never deleted).
CREATE TABLE platform.design_system_directory (
  system_id text PRIMARY KEY,
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  tenant_key text NOT NULL CHECK (tenant_key ~ '^[a-z][a-z0-9-]{2,62}$'),
  published boolean NOT NULL DEFAULT false,
  FOREIGN KEY (tenant_id, system_id) REFERENCES platform.design_system(tenant_id, system_id)
);
