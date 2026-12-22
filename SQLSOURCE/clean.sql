-- =====================================================================================
-- clean.sql: plain DDL of the platform schema, for importing into DrawDB (drawdb.app)
-- =====================================================================================
-- Generated from SQLSOURCE/source.sql (= the Flyway migrations on dev at cc063ca).
-- This is a SUBSET of the schema, restricted to what DrawDB's SQL importer can read:
--   included: CREATE SCHEMA, CREATE TABLE (columns, NOT NULL, simple defaults,
--             PRIMARY KEY, UNIQUE, FOREIGN KEY with ON DELETE CASCADE where used),
--             CREATE INDEX for plain column indexes.
--   omitted:  CHECK constraints, row-level security and policies, partial indexes,
--             expression indexes, comments, extensions, SET/SELECT, GRANTs.
-- The authoritative schema is source.sql and db/migrations/. Do not run this file
-- against a real database: it is for diagramming only.
-- =====================================================================================

CREATE SCHEMA IF NOT EXISTS platform;

CREATE TABLE platform.capability (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  code text NOT NULL,
  description text,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT capability_code_key UNIQUE (code),
  CONSTRAINT capability_pkey PRIMARY KEY (id)
);

CREATE TABLE platform.permission (
  code text NOT NULL,
  description text NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT permission_pkey PRIMARY KEY (code)
);

CREATE TABLE platform.platform_user (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  display_name text,
  email text,
  status text DEFAULT 'ACTIVE' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT platform_user_pkey PRIMARY KEY (id)
);

CREATE TABLE platform.product (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  code text NOT NULL,
  name text NOT NULL,
  active boolean DEFAULT true NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT product_code_key UNIQUE (code),
  CONSTRAINT product_pkey PRIMARY KEY (id)
);

CREATE TABLE platform.role (
  code text NOT NULL,
  scope text NOT NULL,
  description text NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT role_pkey PRIMARY KEY (code),
  CONSTRAINT uq_role_code_scope UNIQUE (code, scope)
);

CREATE TABLE platform.tenant (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_key text NOT NULL,
  name text NOT NULL,
  status text DEFAULT 'PROVISIONING' NOT NULL,
  security_version integer DEFAULT 1 NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  deleted_at timestamptz,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT tenant_pkey PRIMARY KEY (id),
  CONSTRAINT tenant_tenant_key_key UNIQUE (tenant_key)
);

CREATE TABLE platform.chat_outbox (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  event_id uuid NOT NULL,
  aggregate_type text NOT NULL,
  aggregate_id uuid NOT NULL,
  aggregate_version bigint NOT NULL,
  event_type text NOT NULL,
  event_version integer DEFAULT 1 NOT NULL,
  payload jsonb NOT NULL,
  correlation_id uuid,
  status text DEFAULT 'PENDING' NOT NULL,
  attempts integer DEFAULT 0 NOT NULL,
  next_attempt_at timestamptz DEFAULT now() NOT NULL,
  locked_until timestamptz,
  locked_by text,
  published_at timestamptz,
  last_error_code text,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_outbox_pkey PRIMARY KEY (id),
  CONSTRAINT chat_outbox_tenant_id_event_id_key UNIQUE (tenant_id, event_id),
  CONSTRAINT chat_outbox_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT chat_outbox_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.chat_pending_work (
  tenant_id uuid NOT NULL,
  kind text NOT NULL,
  due_at timestamptz,
  CONSTRAINT chat_pending_work_pkey PRIMARY KEY (tenant_id, kind),
  CONSTRAINT chat_pending_work_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.design_system_font (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  sha256 text NOT NULL,
  size_bytes integer NOT NULL,
  data bytea NOT NULL,
  published_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  comments text,
  CONSTRAINT design_system_font_pkey PRIMARY KEY (id),
  CONSTRAINT design_system_font_tenant_id_sha256_key UNIQUE (tenant_id, sha256),
  CONSTRAINT design_system_font_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.design_tenant_setting (
  tenant_id uuid NOT NULL,
  widget_saved boolean DEFAULT false NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT design_tenant_setting_pkey PRIMARY KEY (tenant_id),
  CONSTRAINT design_tenant_setting_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.external_identity (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  issuer text NOT NULL,
  subject text NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT external_identity_issuer_subject_key UNIQUE (issuer, subject),
  CONSTRAINT external_identity_pkey PRIMARY KEY (id),
  CONSTRAINT external_identity_user_id_issuer_key UNIQUE (user_id, issuer),
  CONSTRAINT external_identity_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user (id)
);

CREATE TABLE platform.idempotency_request (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  user_id uuid NOT NULL,
  idempotency_key text NOT NULL,
  request_hash text NOT NULL,
  resource_id uuid NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT idempotency_request_pkey PRIMARY KEY (id),
  CONSTRAINT idempotency_request_user_id_idempotency_key_key UNIQUE (user_id, idempotency_key),
  CONSTRAINT idempotency_request_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user (id)
);

CREATE TABLE platform.organization (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  name text NOT NULL,
  status text DEFAULT 'ACTIVE' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT organization_pkey PRIMARY KEY (id),
  CONSTRAINT organization_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT organization_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.plan (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  product_id uuid NOT NULL,
  code text NOT NULL,
  name text NOT NULL,
  active boolean DEFAULT true NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT plan_id_product_id_key UNIQUE (id, product_id),
  CONSTRAINT plan_pkey PRIMARY KEY (id),
  CONSTRAINT plan_product_id_code_key UNIQUE (product_id, code),
  CONSTRAINT plan_product_id_fkey FOREIGN KEY (product_id) REFERENCES platform.product (id)
);

CREATE TABLE platform.role_permission (
  role_code text NOT NULL,
  permission_code text NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT role_permission_pkey PRIMARY KEY (role_code, permission_code),
  CONSTRAINT role_permission_permission_code_fkey FOREIGN KEY (permission_code) REFERENCES platform.permission (code),
  CONSTRAINT role_permission_role_code_fkey FOREIGN KEY (role_code) REFERENCES platform.role (code)
);

CREATE TABLE platform.tenant_audit_event (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  actor_user_id uuid,
  action text NOT NULL,
  resource_type text NOT NULL,
  resource_id uuid,
  details jsonb DEFAULT '{}' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT tenant_audit_event_pkey PRIMARY KEY (id),
  CONSTRAINT tenant_audit_event_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT tenant_audit_event_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES platform.platform_user (id),
  CONSTRAINT tenant_audit_event_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.tenant_capability_override (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  capability_id uuid NOT NULL,
  enabled boolean NOT NULL,
  limit_value bigint,
  reason text NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT tenant_capability_override_pkey PRIMARY KEY (id),
  CONSTRAINT tenant_capability_override_tenant_id_capability_id_key UNIQUE (tenant_id, capability_id),
  CONSTRAINT tenant_capability_override_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT tenant_capability_override_capability_id_fkey FOREIGN KEY (capability_id) REFERENCES platform.capability (id),
  CONSTRAINT tenant_capability_override_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.tenant_membership (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  user_id uuid NOT NULL,
  role_code text NOT NULL,
  status text DEFAULT 'ACTIVE' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  revoked_at timestamptz,
  created_by text,
  updated_by text,
  comments text,
  role_scope text DEFAULT 'TENANT' NOT NULL,
  CONSTRAINT tenant_membership_pkey PRIMARY KEY (id),
  CONSTRAINT tenant_membership_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT tenant_membership_tenant_id_user_id_key UNIQUE (tenant_id, user_id),
  CONSTRAINT fk_tenant_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role (code, scope),
  CONSTRAINT tenant_membership_role_code_fkey FOREIGN KEY (role_code) REFERENCES platform.role (code),
  CONSTRAINT tenant_membership_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT tenant_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user (id)
);

CREATE TABLE platform.tenant_outbox (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  event_type text NOT NULL,
  aggregate_id uuid NOT NULL,
  payload jsonb NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  published_at timestamptz,
  attempts integer DEFAULT 0 NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT tenant_outbox_pkey PRIMARY KEY (id),
  CONSTRAINT tenant_outbox_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT tenant_outbox_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.tenant_settings (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  settings jsonb DEFAULT '{}' NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT tenant_settings_pkey PRIMARY KEY (id),
  CONSTRAINT tenant_settings_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT tenant_settings_tenant_id_key UNIQUE (tenant_id),
  CONSTRAINT tenant_settings_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.chat_agent (
  tenant_id uuid NOT NULL,
  user_id uuid NOT NULL,
  workforce_status text DEFAULT 'OFFLINE' NOT NULL,
  max_concurrent integer DEFAULT 3 NOT NULL,
  active_count integer DEFAULT 0 NOT NULL,
  reserved_count integer DEFAULT 0 NOT NULL,
  max_pending_offers integer DEFAULT 1 NOT NULL,
  last_assigned_at timestamptz,
  version bigint DEFAULT 0 NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_agent_pkey PRIMARY KEY (tenant_id, user_id),
  CONSTRAINT chat_agent_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_agent_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership (tenant_id, user_id)
);

CREATE TABLE platform.organization_membership (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  organization_id uuid NOT NULL,
  user_id uuid NOT NULL,
  role_code text NOT NULL,
  status text DEFAULT 'ACTIVE' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  role_scope text DEFAULT 'ORGANIZATION' NOT NULL,
  CONSTRAINT organization_membership_pkey PRIMARY KEY (id),
  CONSTRAINT organization_membership_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT organization_membership_tenant_id_organization_id_user_id_key UNIQUE (tenant_id, organization_id, user_id),
  CONSTRAINT fk_organization_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role (code, scope),
  CONSTRAINT organization_membership_role_code_fkey FOREIGN KEY (role_code) REFERENCES platform.role (code),
  CONSTRAINT organization_membership_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT organization_membership_tenant_id_organization_id_fkey FOREIGN KEY (tenant_id, organization_id) REFERENCES platform.organization (tenant_id, id),
  CONSTRAINT organization_membership_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership (tenant_id, user_id),
  CONSTRAINT organization_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user (id)
);

CREATE TABLE platform.plan_capability (
  plan_id uuid NOT NULL,
  capability_id uuid NOT NULL,
  enabled boolean DEFAULT true NOT NULL,
  limit_value bigint,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT plan_capability_pkey PRIMARY KEY (plan_id, capability_id),
  CONSTRAINT plan_capability_capability_id_fkey FOREIGN KEY (capability_id) REFERENCES platform.capability (id),
  CONSTRAINT plan_capability_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES platform.plan (id)
);

CREATE TABLE platform.subscription (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  product_id uuid NOT NULL,
  plan_id uuid NOT NULL,
  status text DEFAULT 'TRIAL' NOT NULL,
  starts_at timestamptz DEFAULT now() NOT NULL,
  ends_at timestamptz,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT subscription_pkey PRIMARY KEY (id),
  CONSTRAINT subscription_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT subscription_plan_id_product_id_fkey FOREIGN KEY (plan_id, product_id) REFERENCES platform.plan (id, product_id),
  CONSTRAINT subscription_product_id_fkey FOREIGN KEY (product_id) REFERENCES platform.product (id),
  CONSTRAINT subscription_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id)
);

CREATE TABLE platform.workspace (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  organization_id uuid NOT NULL,
  name text NOT NULL,
  status text DEFAULT 'ACTIVE' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT workspace_pkey PRIMARY KEY (id),
  CONSTRAINT workspace_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT workspace_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT workspace_tenant_id_organization_id_fkey FOREIGN KEY (tenant_id, organization_id) REFERENCES platform.organization (tenant_id, id)
);

CREATE TABLE platform.chat_agent_session (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  user_id uuid NOT NULL,
  client_session_id uuid NOT NULL,
  status text DEFAULT 'CONNECTED' NOT NULL,
  last_heartbeat_at timestamptz DEFAULT now() NOT NULL,
  lease_expires_at timestamptz NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_agent_session_pkey PRIMARY KEY (id),
  CONSTRAINT chat_agent_session_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT chat_agent_session_tenant_id_user_id_client_session_id_key UNIQUE (tenant_id, user_id, client_session_id),
  CONSTRAINT chat_agent_session_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_agent_session_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.chat_agent (tenant_id, user_id)
);

CREATE TABLE platform.chat_contact (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  platform_user_id uuid,
  display_name text,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_contact_pkey PRIMARY KEY (id),
  CONSTRAINT chat_contact_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id),
  CONSTRAINT chat_contact_platform_user_id_fkey FOREIGN KEY (platform_user_id) REFERENCES platform.platform_user (id),
  CONSTRAINT chat_contact_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_contact_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id)
);

CREATE TABLE platform.chat_inbox (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  code text NOT NULL,
  name text NOT NULL,
  status text DEFAULT 'ACTIVE' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_inbox_pkey PRIMARY KEY (id),
  CONSTRAINT chat_inbox_tenant_id_workspace_id_code_key UNIQUE (tenant_id, workspace_id, code),
  CONSTRAINT chat_inbox_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id),
  CONSTRAINT chat_inbox_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_inbox_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id)
);

CREATE TABLE platform.workspace_membership (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  user_id uuid NOT NULL,
  role_code text NOT NULL,
  status text DEFAULT 'ACTIVE' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  role_scope text DEFAULT 'WORKSPACE' NOT NULL,
  CONSTRAINT workspace_membership_pkey PRIMARY KEY (id),
  CONSTRAINT workspace_membership_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT workspace_membership_tenant_id_workspace_id_user_id_key UNIQUE (tenant_id, workspace_id, user_id),
  CONSTRAINT fk_workspace_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role (code, scope),
  CONSTRAINT workspace_membership_role_code_fkey FOREIGN KEY (role_code) REFERENCES platform.role (code),
  CONSTRAINT workspace_membership_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT workspace_membership_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership (tenant_id, user_id),
  CONSTRAINT workspace_membership_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id),
  CONSTRAINT workspace_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user (id)
);

CREATE TABLE platform.chat_agent_inbox (
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  user_id uuid NOT NULL,
  enabled boolean DEFAULT true NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_agent_inbox_pkey PRIMARY KEY (tenant_id, inbox_id, user_id),
  CONSTRAINT chat_agent_inbox_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_agent_inbox_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.chat_agent (tenant_id, user_id),
  CONSTRAINT chat_agent_inbox_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id),
  CONSTRAINT chat_agent_inbox_tenant_id_workspace_id_inbox_id_fkey FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox (tenant_id, workspace_id, id),
  CONSTRAINT chat_agent_inbox_tenant_id_workspace_id_user_id_fkey FOREIGN KEY (tenant_id, workspace_id, user_id) REFERENCES platform.workspace_membership (tenant_id, workspace_id, user_id)
);

CREATE TABLE platform.chat_conversation (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  contact_id uuid NOT NULL,
  lifecycle text DEFAULT 'OPEN' NOT NULL,
  handling_state text DEFAULT 'UNASSIGNED' NOT NULL,
  subject text,
  last_message_seq bigint DEFAULT 0 NOT NULL,
  last_message_at timestamptz DEFAULT now() NOT NULL,
  closed_at timestamptz,
  close_reason text,
  version bigint DEFAULT 0 NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_conversation_pkey PRIMARY KEY (id),
  CONSTRAINT chat_conversation_tenant_id_workspace_id_id_contact_id_key UNIQUE (tenant_id, workspace_id, id, contact_id),
  CONSTRAINT chat_conversation_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id),
  CONSTRAINT chat_conversation_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_conversation_tenant_id_workspace_id_contact_id_fkey FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact (tenant_id, workspace_id, id),
  CONSTRAINT chat_conversation_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id),
  CONSTRAINT chat_conversation_tenant_id_workspace_id_inbox_id_fkey FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox (tenant_id, workspace_id, id)
);

CREATE TABLE platform.chat_widget_site (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  name text NOT NULL,
  public_key text NOT NULL,
  allowed_origins text[] DEFAULT '{}' NOT NULL,
  allow_anonymous boolean DEFAULT false NOT NULL,
  enabled boolean DEFAULT true NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_widget_site_pkey PRIMARY KEY (id),
  CONSTRAINT chat_widget_site_public_key_key UNIQUE (public_key),
  CONSTRAINT chat_widget_site_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id),
  CONSTRAINT chat_widget_site_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_widget_site_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id),
  CONSTRAINT chat_widget_site_tenant_id_workspace_id_inbox_id_fkey FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox (tenant_id, workspace_id, id)
);

CREATE TABLE platform.chat_participant (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  participant_type text NOT NULL,
  contact_id uuid,
  user_id uuid,
  joined_at timestamptz DEFAULT now() NOT NULL,
  left_at timestamptz,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_participant_pkey PRIMARY KEY (id),
  CONSTRAINT chat_participant_tenant_id_workspace_id_conversation_id_id_key UNIQUE (tenant_id, workspace_id, conversation_id, id),
  CONSTRAINT chat_participant_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id),
  CONSTRAINT chat_participant_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_participant_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership (tenant_id, user_id),
  CONSTRAINT chat_participant_tenant_id_workspace_id_contact_id_fkey FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact (tenant_id, workspace_id, id),
  CONSTRAINT chat_participant_tenant_id_workspace_id_conversation_id_co_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id, contact_id) REFERENCES platform.chat_conversation (tenant_id, workspace_id, id, contact_id),
  CONSTRAINT chat_participant_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation (tenant_id, workspace_id, id),
  CONSTRAINT chat_participant_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id),
  CONSTRAINT chat_participant_tenant_id_workspace_id_user_id_fkey FOREIGN KEY (tenant_id, workspace_id, user_id) REFERENCES platform.workspace_membership (tenant_id, workspace_id, user_id)
);

CREATE TABLE platform.chat_queue_entry (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  status text DEFAULT 'WAITING' NOT NULL,
  queued_at timestamptz DEFAULT now() NOT NULL,
  next_attempt_at timestamptz DEFAULT now() NOT NULL,
  attempt_count integer DEFAULT 0 NOT NULL,
  last_declined_user_id uuid,
  version bigint DEFAULT 0 NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_queue_entry_pkey PRIMARY KEY (id),
  CONSTRAINT chat_queue_entry_tenant_id_workspace_id_conversation_id_id_key UNIQUE (tenant_id, workspace_id, conversation_id, id),
  CONSTRAINT chat_queue_entry_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id),
  CONSTRAINT chat_queue_entry_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_queue_entry_tenant_id_last_declined_user_id_fkey FOREIGN KEY (tenant_id, last_declined_user_id) REFERENCES platform.chat_agent (tenant_id, user_id),
  CONSTRAINT chat_queue_entry_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation (tenant_id, workspace_id, id),
  CONSTRAINT chat_queue_entry_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id),
  CONSTRAINT chat_queue_entry_tenant_id_workspace_id_inbox_id_fkey FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox (tenant_id, workspace_id, id)
);

CREATE TABLE platform.chat_visitor_session (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  widget_site_id uuid NOT NULL,
  contact_id uuid NOT NULL,
  token_hash bytea NOT NULL,
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz,
  last_seen_at timestamptz DEFAULT now() NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_visitor_session_pkey PRIMARY KEY (id),
  CONSTRAINT chat_visitor_session_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT chat_visitor_session_tenant_id_token_hash_key UNIQUE (tenant_id, token_hash),
  CONSTRAINT chat_visitor_session_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_visitor_session_tenant_id_workspace_id_contact_id_fkey FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact (tenant_id, workspace_id, id),
  CONSTRAINT chat_visitor_session_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id),
  CONSTRAINT chat_visitor_session_tenant_id_workspace_id_widget_site_id_fkey FOREIGN KEY (tenant_id, workspace_id, widget_site_id) REFERENCES platform.chat_widget_site (tenant_id, workspace_id, id)
);

CREATE TABLE platform.chat_widget_config (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  widget_site_id uuid NOT NULL,
  settings jsonb DEFAULT '{}' NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_widget_config_pkey PRIMARY KEY (id),
  CONSTRAINT chat_widget_config_tenant_id_widget_site_id_key UNIQUE (tenant_id, widget_site_id),
  CONSTRAINT chat_widget_config_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_widget_config_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id),
  CONSTRAINT chat_widget_config_tenant_id_workspace_id_widget_site_id_fkey FOREIGN KEY (tenant_id, workspace_id, widget_site_id) REFERENCES platform.chat_widget_site (tenant_id, workspace_id, id)
);

CREATE TABLE platform.chat_assignment (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  queue_entry_id uuid NOT NULL,
  agent_user_id uuid NOT NULL,
  status text NOT NULL,
  source text NOT NULL,
  offered_at timestamptz,
  offer_expires_at timestamptz,
  accepted_at timestamptz,
  released_at timestamptz,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_assignment_pkey PRIMARY KEY (id),
  CONSTRAINT chat_assignment_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT chat_assignment_tenant_id_agent_user_id_fkey FOREIGN KEY (tenant_id, agent_user_id) REFERENCES platform.chat_agent (tenant_id, user_id),
  CONSTRAINT chat_assignment_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_assignment_tenant_id_workspace_id_agent_user_id_fkey FOREIGN KEY (tenant_id, workspace_id, agent_user_id) REFERENCES platform.workspace_membership (tenant_id, workspace_id, user_id),
  CONSTRAINT chat_assignment_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation (tenant_id, workspace_id, id),
  CONSTRAINT chat_assignment_tenant_id_workspace_id_conversation_id_que_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id, queue_entry_id) REFERENCES platform.chat_queue_entry (tenant_id, workspace_id, conversation_id, id),
  CONSTRAINT chat_assignment_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id)
);

CREATE TABLE platform.chat_message (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  participant_id uuid NOT NULL,
  conversation_seq bigint NOT NULL,
  client_message_id uuid,
  request_hash bytea,
  message_type text DEFAULT 'TEXT' NOT NULL,
  body text NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT chat_message_pkey PRIMARY KEY (id),
  CONSTRAINT chat_message_tenant_id_conversation_id_conversation_seq_key UNIQUE (tenant_id, conversation_id, conversation_seq),
  CONSTRAINT chat_message_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT chat_message_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_message_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation (tenant_id, workspace_id, id),
  CONSTRAINT chat_message_tenant_id_workspace_id_conversation_id_partic_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id, participant_id) REFERENCES platform.chat_participant (tenant_id, workspace_id, conversation_id, id),
  CONSTRAINT chat_message_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id)
);

CREATE TABLE platform.chat_read_cursor (
  tenant_id uuid NOT NULL,
  workspace_id uuid NOT NULL,
  conversation_id uuid NOT NULL,
  participant_id uuid NOT NULL,
  last_read_seq bigint DEFAULT 0 NOT NULL,
  last_read_at timestamptz DEFAULT now() NOT NULL,
  created_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  last_delivered_seq bigint DEFAULT 0 NOT NULL,
  CONSTRAINT chat_read_cursor_pkey PRIMARY KEY (tenant_id, conversation_id, participant_id),
  CONSTRAINT chat_read_cursor_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id),
  CONSTRAINT chat_read_cursor_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation (tenant_id, workspace_id, id),
  CONSTRAINT chat_read_cursor_tenant_id_workspace_id_conversation_id_pa_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id, participant_id) REFERENCES platform.chat_participant (tenant_id, workspace_id, conversation_id, id),
  CONSTRAINT chat_read_cursor_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace (tenant_id, id)
);

-- Tables in a reference cycle: created first, their foreign keys added below.
CREATE TABLE platform.design_system (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  system_id text NOT NULL,
  is_default boolean NOT NULL,
  label text,
  draft_input text,
  draft_updated_at timestamptz,
  widget jsonb,
  current_version text,
  deleted_at timestamptz,
  created_at timestamptz DEFAULT now() NOT NULL,
  updated_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  updated_by text,
  comments text,
  CONSTRAINT design_system_pkey PRIMARY KEY (id),
  CONSTRAINT design_system_system_id_key UNIQUE (system_id),
  CONSTRAINT design_system_tenant_id_id_key UNIQUE (tenant_id, id),
  CONSTRAINT design_system_tenant_id_system_id_key UNIQUE (tenant_id, system_id)
);

CREATE TABLE platform.design_system_directory (
  system_id text NOT NULL,
  tenant_id uuid NOT NULL,
  tenant_key text NOT NULL,
  published boolean DEFAULT false NOT NULL,
  CONSTRAINT design_system_directory_pkey PRIMARY KEY (system_id)
);

CREATE TABLE platform.design_system_version (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  tenant_id uuid NOT NULL,
  design_system_id uuid NOT NULL,
  version text NOT NULL,
  canonical_version text NOT NULL,
  reason text NOT NULL,
  label text NOT NULL,
  extends_system text,
  input text NOT NULL,
  tokens_css text NOT NULL,
  tokens_json text NOT NULL,
  manifest_json text NOT NULL,
  published_at timestamptz DEFAULT now() NOT NULL,
  created_by text,
  comments text,
  CONSTRAINT design_system_version_pkey PRIMARY KEY (id),
  CONSTRAINT design_system_version_tenant_id_design_system_id_version_key UNIQUE (tenant_id, design_system_id, version)
);

-- Foreign keys of the cyclic tables.
ALTER TABLE platform.design_system ADD CONSTRAINT design_system_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id);
ALTER TABLE platform.design_system ADD CONSTRAINT fk_design_system_current_version FOREIGN KEY (tenant_id, id, current_version) REFERENCES platform.design_system_version (tenant_id, design_system_id, version);
ALTER TABLE platform.design_system_directory ADD CONSTRAINT design_system_directory_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id);
ALTER TABLE platform.design_system_directory ADD CONSTRAINT design_system_directory_tenant_id_system_id_fkey FOREIGN KEY (tenant_id, system_id) REFERENCES platform.design_system (tenant_id, system_id);
ALTER TABLE platform.design_system_version ADD CONSTRAINT design_system_version_tenant_id_design_system_id_fkey FOREIGN KEY (tenant_id, design_system_id) REFERENCES platform.design_system (tenant_id, id);
ALTER TABLE platform.design_system_version ADD CONSTRAINT design_system_version_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant (id);

CREATE INDEX ix_chat_assignment_agent ON platform.chat_assignment (tenant_id, agent_user_id, status);
CREATE INDEX ix_chat_conversation_contact ON platform.chat_conversation (tenant_id, contact_id, last_message_at, id);
CREATE INDEX ix_chat_conversation_inbox ON platform.chat_conversation (tenant_id, inbox_id, lifecycle, last_message_at, id);
CREATE INDEX ix_chat_conversation_workspace_created ON platform.chat_conversation (tenant_id, workspace_id, created_at);
CREATE INDEX ix_chat_pending_work_due ON platform.chat_pending_work (kind, due_at);
CREATE INDEX ix_chat_visitor_session_contact ON platform.chat_visitor_session (tenant_id, contact_id, widget_site_id);
CREATE INDEX ix_design_system_directory_tenant ON platform.design_system_directory (tenant_id);
CREATE INDEX ix_design_system_version_list ON platform.design_system_version (tenant_id, design_system_id, published_at);
CREATE INDEX ix_org_tenant ON platform.organization (tenant_id);
CREATE INDEX ix_organization_member_user ON platform.organization_membership (tenant_id, user_id);
CREATE INDEX ix_tenant_status_created ON platform.tenant (status, created_at);
CREATE INDEX ix_audit_tenant_time ON platform.tenant_audit_event (tenant_id, created_at);
CREATE INDEX ix_tenant_member_user ON platform.tenant_membership (user_id, tenant_id);
CREATE INDEX ix_workspace_tenant_org ON platform.workspace (tenant_id, organization_id);
CREATE INDEX ix_workspace_member_user ON platform.workspace_membership (tenant_id, user_id);

-- Skipped indexes (partial or expression, not representable): 15
-- Skipped column defaults (not representable): 0
