-- DDL V58.1: agent.knowledge_source (ddl)
-- Source: platform-aiagent, Phase 3 (docs/adr/0008 there)

-- Which datasets of the knowledge appliance (RAGFlow) belong to a tenant, and who may be answered from
-- each. The appliance has one account for all tenants: this table is what keeps their knowledge apart.
-- audience: 'customer' may be shown to the tenant's customers, 'staff' only to its own people.
CREATE TABLE agent.knowledge_source (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  dataset_id text NOT NULL,
  audience text NOT NULL CHECK (audience IN ('customer', 'staff')),
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text NOT NULL,
  UNIQUE (tenant_id, audience),
  -- A dataset belongs to one tenant, whatever any row-level policy shows the writer
  UNIQUE (dataset_id)
);
