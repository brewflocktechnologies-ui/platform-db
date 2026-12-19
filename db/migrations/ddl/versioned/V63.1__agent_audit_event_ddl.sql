-- DDL V63.1: agent.audit_event (ddl)
-- Source: platform-aiagent, Phase 4. The shape of platform.tenant_audit_event (V19).

-- Who did what to what, for the actions of the AI agent a person must be able to answer for: decisions on
-- approvals, tools that changed something, memory erased, limits changed. details holds names, hashes and
-- counts: never what a person wrote, never the arguments of a call in clear.
CREATE TABLE agent.audit_event (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  -- NULL: the service itself (an expiry, a background job)
  actor_user_id uuid REFERENCES platform.platform_user(id),
  action text NOT NULL,
  resource_type text NOT NULL,
  resource_id uuid,
  details jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);
