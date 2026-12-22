CREATE TABLE platform.tenants (
  id uuid NOT NULL,
  tenant_key text NOT NULL,
  "name" text NOT NULL,
  status text NOT NULL,
  security_version int4 NOT NULL,
  created_at timestamptz NOT NULL,
  updated_at timestamptz NOT NULL,
  deleted_at timestamptz,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT tenant_pkey PRIMARY KEY (id)
);

CREATE TABLE platform.products (
  id uuid NOT NULL,
  code text NOT NULL,
  "name" text NOT NULL,
  active bool NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT product_pkey PRIMARY KEY (id)
);

CREATE TABLE platform."plans" (
  id uuid NOT NULL,
  product_id uuid NOT NULL,
  code text NOT NULL,
  "name" text NOT NULL,
  active bool NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT plan_pkey PRIMARY KEY (id),
  CONSTRAINT plan_product_id_fkey FOREIGN KEY (product_id) REFERENCES platform.products(id)
);

CREATE TABLE platform.capabilities (
  id uuid NOT NULL,
  code text NOT NULL,
  description text,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT capability_pkey PRIMARY KEY (id)
);

CREATE TABLE platform.plan_capabilities (
  plan_id uuid NOT NULL,
  capability_id uuid NOT NULL,
  enabled bool NOT NULL,
  limit_value int8,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT plan_capability_capability_id_fkey FOREIGN KEY (capability_id) REFERENCES platform.capabilities(id),
  CONSTRAINT plan_capability_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES platform."plans"(id)
);

CREATE TABLE platform."subscriptions" (
  id uuid NOT NULL,
  tenant_id uuid NOT NULL,
  product_id uuid NOT NULL,
  plan_id uuid NOT NULL,
  status text NOT NULL,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz,
  created_at timestamptz NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT subscription_pkey PRIMARY KEY (id),
  CONSTRAINT subscription_plan_id_product_id_fkey FOREIGN KEY (plan_id, product_id) REFERENCES platform."plans"(id, product_id),
  CONSTRAINT subscription_product_id_fkey FOREIGN KEY (product_id) REFERENCES platform.products(id),
  CONSTRAINT subscription_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id)
);

CREATE TABLE platform.organizations (
  id uuid NOT NULL,
  tenant_id uuid NOT NULL,
  "name" text NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT organization_pkey PRIMARY KEY (id),
  CONSTRAINT organization_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id)
);

CREATE TABLE platform.workspaces (
  id uuid NOT NULL,
  tenant_id uuid NOT NULL,
  organization_id uuid NOT NULL,
  "name" text NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT workspace_pkey PRIMARY KEY (id),
  CONSTRAINT workspace_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id),
  CONSTRAINT workspace_tenant_id_organization_id_fkey FOREIGN KEY (tenant_id, organization_id) REFERENCES platform.organizations(tenant_id, id)
);


CREATE TABLE platform.channels (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  "name" text NOT NULL,
  active boolean NOT NULL DEFAULT true,
  created_by text,
  updated_by text,
  created_at timestamptz,
  updated_at timestamptz,
  comments text
);

CREATE TABLE platform.chat_inboxes (
  id uuid PRIMARY KEY, tenant_id uuid, workspace_id uuid, code text, "name" text, status text,
  created_at timestamptz, created_by text, updated_by text, comments text,
  channel_id uuid NOT NULL UNIQUE,
  FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspaces(tenant_id, id),
  FOREIGN KEY (channel_id) REFERENCES platform.channels(id)
);

CREATE TABLE platform.chat_widget_sites (
  id uuid PRIMARY KEY, tenant_id uuid, workspace_id uuid, inbox_id uuid, "name" text,
  public_key text, allowed_origins text[], allow_anonymous boolean, enabled boolean,
  created_at timestamptz, created_by text, updated_by text, comments text,
  FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspaces(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inboxes(tenant_id, workspace_id, id)
);

CREATE TABLE platform.platform_users (
  id uuid PRIMARY KEY
);
CREATE TABLE platform."roles" (
  code text PRIMARY KEY, "scope" text NOT NULL,
  UNIQUE (code, "scope")
);
CREATE TABLE platform."permissions" (
  code text PRIMARY KEY
);
CREATE TABLE platform.role_permissions (
  role_code text NOT NULL, permission_code text NOT NULL,
  FOREIGN KEY (role_code) REFERENCES platform."roles"(code),
  FOREIGN KEY (permission_code) REFERENCES platform."permissions"(code)
);
CREATE TABLE platform.external_identities (
  id uuid PRIMARY KEY, user_id uuid NOT NULL,
  issuer text NOT NULL, subject text NOT NULL,
  UNIQUE (user_id, issuer), UNIQUE (issuer, subject),
  FOREIGN KEY (user_id) REFERENCES platform.platform_users(id)
);
CREATE TABLE platform.tenant_memberships (
  id uuid PRIMARY KEY, tenant_id uuid NOT NULL, user_id uuid NOT NULL,
  role_code text NOT NULL, role_scope text NOT NULL,
  UNIQUE (tenant_id, user_id), UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id),
  FOREIGN KEY (user_id) REFERENCES platform.platform_users(id),
  FOREIGN KEY (role_code, role_scope) REFERENCES platform."roles"(code, "scope")
);
CREATE TABLE platform.organization_memberships (
  id uuid PRIMARY KEY, tenant_id uuid NOT NULL,
  organization_id uuid NOT NULL, user_id uuid NOT NULL,
  role_code text NOT NULL, role_scope text NOT NULL,
  UNIQUE (tenant_id, organization_id, user_id), UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, organization_id)
    REFERENCES platform.organizations(tenant_id, id),
  FOREIGN KEY (tenant_id, user_id)
    REFERENCES platform.tenant_memberships(tenant_id, user_id),
  FOREIGN KEY (role_code, role_scope) REFERENCES platform."roles"(code, "scope")
);
CREATE TABLE platform.workspace_memberships (
  id uuid PRIMARY KEY, tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL, user_id uuid NOT NULL,
  role_code text NOT NULL, role_scope text NOT NULL,
  UNIQUE (tenant_id, workspace_id, user_id), UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id)
    REFERENCES platform.workspaces(tenant_id, id),
  FOREIGN KEY (tenant_id, user_id)
    REFERENCES platform.tenant_memberships(tenant_id, user_id),
  FOREIGN KEY (role_code, role_scope) REFERENCES platform."roles"(code, "scope")
);
CREATE TABLE platform.tenant_settings (
  id uuid PRIMARY KEY, tenant_id uuid NOT NULL UNIQUE,
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id)
);
CREATE TABLE platform.tenant_audit_events (
  id uuid PRIMARY KEY, tenant_id uuid NOT NULL, actor_user_id uuid,
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id),
  FOREIGN KEY (actor_user_id) REFERENCES platform.platform_users(id)
);
CREATE TABLE platform.tenant_outboxes (
  id uuid PRIMARY KEY, tenant_id uuid NOT NULL,
  UNIQUE (tenant_id, id),
  FOREIGN KEY (tenant_id) REFERENCES platform.tenants(id)
);
CREATE TABLE platform.idempotency_requests (
  id uuid PRIMARY KEY, user_id uuid NOT NULL,
  idempotency_key text NOT NULL,
  UNIQUE (user_id, idempotency_key),
  FOREIGN KEY (user_id) REFERENCES platform.platform_users(id)
);
CREATE TABLE platform.chat_agents (
  tenant_id uuid NOT NULL, user_id uuid NOT NULL,
  PRIMARY KEY (tenant_id, user_id),
  FOREIGN KEY (tenant_id, user_id)
    REFERENCES platform.tenant_memberships(tenant_id, user_id)
);
CREATE TABLE platform.chat_agent_inboxes (
  tenant_id uuid NOT NULL, workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL, user_id uuid NOT NULL,
  PRIMARY KEY (tenant_id, inbox_id, user_id),
  FOREIGN KEY (tenant_id, user_id)
    REFERENCES platform.chat_agents(tenant_id, user_id),
  FOREIGN KEY (tenant_id, workspace_id, inbox_id)
    REFERENCES platform.chat_inboxes(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, user_id)
    REFERENCES platform.workspace_memberships(tenant_id, workspace_id, user_id)
);