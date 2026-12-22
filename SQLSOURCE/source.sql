-- =====================================================================================
-- source.sql: single source of truth for the platform schema
-- =====================================================================================
-- Generated from the Flyway migrations on branch dev at commit cc063ca
-- (db/migrations/ddl/versioned, 213 scripts; the DML seed scripts are NOT included).
-- Contains all 42 tables in schema platform (tenant, identity, organisation, product, plan,
-- chat_*, design_*, agent_* ... as created by the migrations), with their constraints,
-- indexes, comments and row-level security. Table grants and roles are not included.
--
-- This file is generated. It is an inventory of the current schema, not a migration:
-- Flyway applies db/migrations/ only. Do not run this file against a database that already
-- has Flyway history; it is for building a reference copy from scratch, or for diffing.
--
-- Regenerate (throwaway Postgres 18, empty database 'platform', migrations applied first):
--   pg_dump -s -n platform --no-owner --no-privileges -d platform
-- Verify with: docker exec <db> pg_dump -s -n platform -d platform  (compare with this file)
-- =====================================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

--
-- PostgreSQL database dump
--


-- Dumped from database version 18.7
-- Dumped by pg_dump version 18.7

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: platform; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA platform;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: capability; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.capability (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text NOT NULL,
    description text,
    created_by text,
    updated_by text,
    comments text
);


--
-- Name: chat_agent; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_agent (
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    workforce_status text DEFAULT 'OFFLINE'::text NOT NULL,
    max_concurrent integer DEFAULT 3 NOT NULL,
    active_count integer DEFAULT 0 NOT NULL,
    reserved_count integer DEFAULT 0 NOT NULL,
    max_pending_offers integer DEFAULT 1 NOT NULL,
    last_assigned_at timestamp with time zone,
    version bigint DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_agent_active_count_check CHECK ((active_count >= 0)),
    CONSTRAINT chat_agent_max_concurrent_check CHECK ((max_concurrent >= 0)),
    CONSTRAINT chat_agent_max_pending_offers_check CHECK ((max_pending_offers >= 0)),
    CONSTRAINT chat_agent_reserved_count_check CHECK ((reserved_count >= 0)),
    CONSTRAINT chat_agent_workforce_status_check CHECK ((workforce_status = ANY (ARRAY['AVAILABLE'::text, 'BUSY'::text, 'AWAY'::text, 'BREAK'::text, 'OFFLINE'::text])))
);

ALTER TABLE ONLY platform.chat_agent FORCE ROW LEVEL SECURITY;


--
-- Name: chat_agent_inbox; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_agent_inbox (
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    inbox_id uuid NOT NULL,
    user_id uuid NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text
);

ALTER TABLE ONLY platform.chat_agent_inbox FORCE ROW LEVEL SECURITY;


--
-- Name: chat_agent_session; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_agent_session (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    client_session_id uuid NOT NULL,
    status text DEFAULT 'CONNECTED'::text NOT NULL,
    last_heartbeat_at timestamp with time zone DEFAULT now() NOT NULL,
    lease_expires_at timestamp with time zone NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_agent_session_status_check CHECK ((status = ANY (ARRAY['CONNECTED'::text, 'DISCONNECTED'::text, 'STALE'::text])))
);

ALTER TABLE ONLY platform.chat_agent_session FORCE ROW LEVEL SECURITY;


--
-- Name: chat_assignment; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_assignment (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    conversation_id uuid NOT NULL,
    queue_entry_id uuid NOT NULL,
    agent_user_id uuid NOT NULL,
    status text NOT NULL,
    source text NOT NULL,
    offered_at timestamp with time zone,
    offer_expires_at timestamp with time zone,
    accepted_at timestamp with time zone,
    released_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_assignment_check CHECK (((status <> 'OFFERED'::text) OR (offer_expires_at IS NOT NULL))),
    CONSTRAINT chat_assignment_source_check CHECK ((source = ANY (ARRAY['AUTO'::text, 'MANUAL_PICK'::text]))),
    CONSTRAINT chat_assignment_status_check CHECK ((status = ANY (ARRAY['OFFERED'::text, 'ACTIVE'::text, 'DECLINED'::text, 'EXPIRED'::text, 'RELEASED'::text, 'REVOKED'::text])))
);

ALTER TABLE ONLY platform.chat_assignment FORCE ROW LEVEL SECURITY;


--
-- Name: chat_contact; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_contact (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    platform_user_id uuid,
    display_name text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text
);

ALTER TABLE ONLY platform.chat_contact FORCE ROW LEVEL SECURITY;


--
-- Name: chat_conversation; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_conversation (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    inbox_id uuid NOT NULL,
    contact_id uuid NOT NULL,
    lifecycle text DEFAULT 'OPEN'::text NOT NULL,
    handling_state text DEFAULT 'UNASSIGNED'::text NOT NULL,
    subject text,
    last_message_seq bigint DEFAULT 0 NOT NULL,
    last_message_at timestamp with time zone DEFAULT now() NOT NULL,
    closed_at timestamp with time zone,
    close_reason text,
    version bigint DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_conversation_check CHECK (((lifecycle <> 'CLOSED'::text) OR (handling_state = 'UNASSIGNED'::text))),
    CONSTRAINT chat_conversation_handling_state_check CHECK ((handling_state = ANY (ARRAY['UNASSIGNED'::text, 'QUEUED'::text, 'OFFERED'::text, 'HUMAN_ACTIVE'::text]))),
    CONSTRAINT chat_conversation_last_message_seq_check CHECK ((last_message_seq >= 0)),
    CONSTRAINT chat_conversation_lifecycle_check CHECK ((lifecycle = ANY (ARRAY['OPEN'::text, 'CLOSED'::text])))
);

ALTER TABLE ONLY platform.chat_conversation FORCE ROW LEVEL SECURITY;


--
-- Name: chat_inbox; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_inbox (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_inbox_status_check CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'INACTIVE'::text])))
);

ALTER TABLE ONLY platform.chat_inbox FORCE ROW LEVEL SECURITY;


--
-- Name: chat_message; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_message (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    conversation_id uuid NOT NULL,
    participant_id uuid NOT NULL,
    conversation_seq bigint NOT NULL,
    client_message_id uuid,
    request_hash bytea,
    message_type text DEFAULT 'TEXT'::text NOT NULL,
    body text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_message_body_check CHECK ((octet_length(body) <= 8192)),
    CONSTRAINT chat_message_check CHECK (((client_message_id IS NULL) = (request_hash IS NULL))),
    CONSTRAINT chat_message_conversation_seq_check CHECK ((conversation_seq > 0)),
    CONSTRAINT chat_message_message_type_check CHECK ((message_type = ANY (ARRAY['TEXT'::text, 'SYSTEM'::text])))
);

ALTER TABLE ONLY platform.chat_message FORCE ROW LEVEL SECURITY;


--
-- Name: chat_outbox; Type: TABLE; Schema: platform; Owner: -
--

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
    status text DEFAULT 'PENDING'::text NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    next_attempt_at timestamp with time zone DEFAULT now() NOT NULL,
    locked_until timestamp with time zone,
    locked_by text,
    published_at timestamp with time zone,
    last_error_code text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_outbox_attempts_check CHECK ((attempts >= 0)),
    CONSTRAINT chat_outbox_check CHECK (((status <> 'PROCESSING'::text) OR (locked_until IS NOT NULL))),
    CONSTRAINT chat_outbox_status_check CHECK ((status = ANY (ARRAY['PENDING'::text, 'PROCESSING'::text, 'PUBLISHED'::text, 'DEAD'::text])))
);

ALTER TABLE ONLY platform.chat_outbox FORCE ROW LEVEL SECURITY;


--
-- Name: chat_participant; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_participant (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    conversation_id uuid NOT NULL,
    participant_type text NOT NULL,
    contact_id uuid,
    user_id uuid,
    joined_at timestamp with time zone DEFAULT now() NOT NULL,
    left_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_participant_check CHECK ((((participant_type = 'CUSTOMER'::text) AND (contact_id IS NOT NULL) AND (user_id IS NULL)) OR ((participant_type = 'AGENT'::text) AND (user_id IS NOT NULL) AND (contact_id IS NULL)) OR ((participant_type = 'SYSTEM'::text) AND (contact_id IS NULL) AND (user_id IS NULL)))),
    CONSTRAINT chat_participant_participant_type_check CHECK ((participant_type = ANY (ARRAY['CUSTOMER'::text, 'AGENT'::text, 'SYSTEM'::text])))
);

ALTER TABLE ONLY platform.chat_participant FORCE ROW LEVEL SECURITY;


--
-- Name: chat_pending_work; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_pending_work (
    tenant_id uuid NOT NULL,
    kind text NOT NULL,
    due_at timestamp with time zone,
    CONSTRAINT chat_pending_work_kind_check CHECK ((kind = ANY (ARRAY['OUTBOX'::text, 'DISPATCH'::text, 'OFFER_EXPIRY'::text, 'PRESENCE'::text])))
);

ALTER TABLE ONLY platform.chat_pending_work FORCE ROW LEVEL SECURITY;


--
-- Name: chat_queue_entry; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_queue_entry (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    inbox_id uuid NOT NULL,
    conversation_id uuid NOT NULL,
    status text DEFAULT 'WAITING'::text NOT NULL,
    queued_at timestamp with time zone DEFAULT now() NOT NULL,
    next_attempt_at timestamp with time zone DEFAULT now() NOT NULL,
    attempt_count integer DEFAULT 0 NOT NULL,
    last_declined_user_id uuid,
    version bigint DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_queue_entry_attempt_count_check CHECK ((attempt_count >= 0)),
    CONSTRAINT chat_queue_entry_status_check CHECK ((status = ANY (ARRAY['WAITING'::text, 'OFFERED'::text, 'CONSUMED'::text, 'CANCELLED'::text])))
);

ALTER TABLE ONLY platform.chat_queue_entry FORCE ROW LEVEL SECURITY;


--
-- Name: chat_read_cursor; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_read_cursor (
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    conversation_id uuid NOT NULL,
    participant_id uuid NOT NULL,
    last_read_seq bigint DEFAULT 0 NOT NULL,
    last_read_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    last_delivered_seq bigint DEFAULT 0 NOT NULL,
    CONSTRAINT chat_read_cursor_last_delivered_seq_check CHECK ((last_delivered_seq >= 0)),
    CONSTRAINT chat_read_cursor_last_read_seq_check CHECK ((last_read_seq >= 0))
);

ALTER TABLE ONLY platform.chat_read_cursor FORCE ROW LEVEL SECURITY;


--
-- Name: chat_visitor_session; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_visitor_session (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    widget_site_id uuid NOT NULL,
    contact_id uuid NOT NULL,
    token_hash bytea NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    revoked_at timestamp with time zone,
    last_seen_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text
);

ALTER TABLE ONLY platform.chat_visitor_session FORCE ROW LEVEL SECURITY;


--
-- Name: chat_widget_config; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_widget_config (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    widget_site_id uuid NOT NULL,
    settings jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_widget_config_settings_check CHECK (((jsonb_typeof(settings) = 'object'::text) AND (octet_length((settings)::text) <= 32768)))
);

ALTER TABLE ONLY platform.chat_widget_config FORCE ROW LEVEL SECURITY;


--
-- Name: chat_widget_site; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.chat_widget_site (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    inbox_id uuid NOT NULL,
    name text NOT NULL,
    public_key text NOT NULL,
    allowed_origins text[] DEFAULT '{}'::text[] NOT NULL,
    allow_anonymous boolean DEFAULT false NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT chat_widget_site_check CHECK (starts_with(public_key, ((tenant_id)::text || '.'::text)))
);

ALTER TABLE ONLY platform.chat_widget_site FORCE ROW LEVEL SECURITY;


--
-- Name: design_system; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.design_system (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    system_id text NOT NULL,
    is_default boolean NOT NULL,
    label text,
    draft_input text,
    draft_updated_at timestamp with time zone,
    widget jsonb,
    current_version text,
    deleted_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT design_system_check CHECK ((is_default = (POSITION(('--'::text) IN (system_id)) = 0))),
    CONSTRAINT design_system_draft_input_check CHECK (((draft_input IS NULL) OR ((draft_input IS JSON OBJECT) AND (octet_length(draft_input) <= 262144)))),
    CONSTRAINT design_system_label_check CHECK (((label IS NULL) OR (length(label) <= 80))),
    CONSTRAINT design_system_system_id_check CHECK (((length(system_id) <= 64) AND (system_id ~ '^[a-z0-9]+(-[a-z0-9]+)*(--[a-z0-9]+(-[a-z0-9]+)*)?$'::text))),
    CONSTRAINT design_system_widget_check CHECK (((widget IS NULL) OR ((jsonb_typeof(widget) = 'object'::text) AND (octet_length((widget)::text) <= 32768))))
);

ALTER TABLE ONLY platform.design_system FORCE ROW LEVEL SECURITY;


--
-- Name: design_system_directory; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.design_system_directory (
    system_id text NOT NULL,
    tenant_id uuid NOT NULL,
    tenant_key text NOT NULL,
    published boolean DEFAULT false NOT NULL,
    CONSTRAINT design_system_directory_tenant_key_check CHECK ((tenant_key ~ '^[a-z][a-z0-9-]{2,62}$'::text))
);

ALTER TABLE ONLY platform.design_system_directory FORCE ROW LEVEL SECURITY;


--
-- Name: design_system_font; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.design_system_font (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    sha256 text NOT NULL,
    size_bytes integer NOT NULL,
    data bytea NOT NULL,
    published_at timestamp with time zone,
    deleted_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    comments text,
    CONSTRAINT design_system_font_check CHECK ((octet_length(data) = size_bytes)),
    CONSTRAINT design_system_font_sha256_check CHECK ((sha256 ~ '^[0-9a-f]{64}$'::text)),
    CONSTRAINT design_system_font_size_bytes_check CHECK (((size_bytes >= 1) AND (size_bytes <= 2097152)))
);

ALTER TABLE ONLY platform.design_system_font FORCE ROW LEVEL SECURITY;


--
-- Name: design_system_version; Type: TABLE; Schema: platform; Owner: -
--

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
    published_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    comments text,
    CONSTRAINT design_system_version_canonical_version_check CHECK (((length(canonical_version) <= 64) AND (canonical_version ~ '^[0-9A-Za-z][0-9A-Za-z.+-]*$'::text))),
    CONSTRAINT design_system_version_extends_system_check CHECK (((extends_system IS NULL) OR (length(extends_system) <= 64))),
    CONSTRAINT design_system_version_input_check CHECK (((input IS JSON OBJECT) AND (octet_length(input) <= 262144))),
    CONSTRAINT design_system_version_label_check CHECK ((length(label) <= 80)),
    CONSTRAINT design_system_version_manifest_json_check CHECK (((manifest_json IS JSON OBJECT) AND (octet_length(manifest_json) <= 1048576))),
    CONSTRAINT design_system_version_reason_check CHECK ((reason = ANY (ARRAY['PUBLISH'::text, 'RECOMPILE'::text]))),
    CONSTRAINT design_system_version_tokens_css_check CHECK ((octet_length(tokens_css) <= 1048576)),
    CONSTRAINT design_system_version_tokens_json_check CHECK (((tokens_json IS JSON) AND (octet_length(tokens_json) <= 1048576))),
    CONSTRAINT design_system_version_version_check CHECK (((length(version) <= 64) AND (version ~ '^[0-9A-Za-z][0-9A-Za-z.+-]*$'::text)))
);

ALTER TABLE ONLY platform.design_system_version FORCE ROW LEVEL SECURITY;


--
-- Name: design_tenant_setting; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.design_tenant_setting (
    tenant_id uuid NOT NULL,
    widget_saved boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text
);

ALTER TABLE ONLY platform.design_tenant_setting FORCE ROW LEVEL SECURITY;


--
-- Name: external_identity; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.external_identity (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    issuer text NOT NULL,
    subject text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text
);


--
-- Name: idempotency_request; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.idempotency_request (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    idempotency_key text NOT NULL,
    request_hash text NOT NULL,
    resource_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT idempotency_request_idempotency_key_check CHECK (((length(idempotency_key) >= 8) AND (length(idempotency_key) <= 128)))
);

ALTER TABLE ONLY platform.idempotency_request FORCE ROW LEVEL SECURITY;


--
-- Name: organization; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.organization (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    name text NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT organization_status_check CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'SUSPENDED'::text, 'ARCHIVED'::text])))
);

ALTER TABLE ONLY platform.organization FORCE ROW LEVEL SECURITY;


--
-- Name: organization_membership; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.organization_membership (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role_code text NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    role_scope text GENERATED ALWAYS AS ('ORGANIZATION'::text) STORED NOT NULL,
    CONSTRAINT organization_membership_status_check CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'REVOKED'::text])))
);

ALTER TABLE ONLY platform.organization_membership FORCE ROW LEVEL SECURITY;


--
-- Name: permission; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.permission (
    code text NOT NULL,
    description text NOT NULL,
    created_by text,
    updated_by text,
    comments text
);


--
-- Name: plan; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.plan (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_id uuid NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_by text,
    updated_by text,
    comments text
);


--
-- Name: plan_capability; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.plan_capability (
    plan_id uuid NOT NULL,
    capability_id uuid NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    limit_value bigint,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT plan_capability_limit_value_check CHECK ((limit_value >= 0))
);


--
-- Name: platform_user; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.platform_user (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    display_name text,
    email text,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT platform_user_status_check CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'SUSPENDED'::text, 'DELETED'::text])))
);


--
-- Name: product; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.product (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    active boolean DEFAULT true NOT NULL,
    created_by text,
    updated_by text,
    comments text
);


--
-- Name: role; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.role (
    code text NOT NULL,
    scope text NOT NULL,
    description text NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT role_scope_check CHECK ((scope = ANY (ARRAY['TENANT'::text, 'ORGANIZATION'::text, 'WORKSPACE'::text])))
);


--
-- Name: role_permission; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.role_permission (
    role_code text NOT NULL,
    permission_code text NOT NULL,
    created_by text,
    updated_by text,
    comments text
);


--
-- Name: subscription; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.subscription (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    product_id uuid NOT NULL,
    plan_id uuid NOT NULL,
    status text DEFAULT 'TRIAL'::text NOT NULL,
    starts_at timestamp with time zone DEFAULT now() NOT NULL,
    ends_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT subscription_status_check CHECK ((status = ANY (ARRAY['TRIAL'::text, 'ACTIVE'::text, 'PAST_DUE'::text, 'CANCELLED'::text, 'EXPIRED'::text])))
);

ALTER TABLE ONLY platform.subscription FORCE ROW LEVEL SECURITY;


--
-- Name: tenant; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.tenant (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_key text NOT NULL,
    name text NOT NULL,
    status text DEFAULT 'PROVISIONING'::text NOT NULL,
    security_version integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT tenant_security_version_check CHECK ((security_version > 0)),
    CONSTRAINT tenant_status_check CHECK ((status = ANY (ARRAY['PROVISIONING'::text, 'ACTIVE'::text, 'SUSPENDED'::text, 'ARCHIVED'::text, 'DELETED'::text]))),
    CONSTRAINT tenant_tenant_key_check CHECK ((tenant_key ~ '^[a-z][a-z0-9-]{2,62}$'::text))
);

ALTER TABLE ONLY platform.tenant FORCE ROW LEVEL SECURITY;


--
-- Name: tenant_audit_event; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.tenant_audit_event (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    actor_user_id uuid,
    action text NOT NULL,
    resource_type text NOT NULL,
    resource_id uuid,
    details jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text
);

ALTER TABLE ONLY platform.tenant_audit_event FORCE ROW LEVEL SECURITY;


--
-- Name: tenant_capability_override; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.tenant_capability_override (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    capability_id uuid NOT NULL,
    enabled boolean NOT NULL,
    limit_value bigint,
    reason text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT tenant_capability_override_limit_value_check CHECK ((limit_value >= 0))
);

ALTER TABLE ONLY platform.tenant_capability_override FORCE ROW LEVEL SECURITY;


--
-- Name: tenant_membership; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.tenant_membership (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role_code text NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone,
    created_by text,
    updated_by text,
    comments text,
    role_scope text GENERATED ALWAYS AS ('TENANT'::text) STORED NOT NULL,
    CONSTRAINT tenant_membership_status_check CHECK ((status = ANY (ARRAY['INVITED'::text, 'ACTIVE'::text, 'REVOKED'::text])))
);

ALTER TABLE ONLY platform.tenant_membership FORCE ROW LEVEL SECURITY;


--
-- Name: tenant_outbox; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.tenant_outbox (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    event_type text NOT NULL,
    aggregate_id uuid NOT NULL,
    payload jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    published_at timestamp with time zone,
    attempts integer DEFAULT 0 NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT tenant_outbox_attempts_check CHECK ((attempts >= 0))
);

ALTER TABLE ONLY platform.tenant_outbox FORCE ROW LEVEL SECURITY;


--
-- Name: tenant_settings; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.tenant_settings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    settings jsonb DEFAULT '{}'::jsonb NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text
);

ALTER TABLE ONLY platform.tenant_settings FORCE ROW LEVEL SECURITY;


--
-- Name: workspace; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.workspace (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    organization_id uuid NOT NULL,
    name text NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    CONSTRAINT workspace_status_check CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'SUSPENDED'::text, 'ARCHIVED'::text])))
);

ALTER TABLE ONLY platform.workspace FORCE ROW LEVEL SECURITY;


--
-- Name: workspace_membership; Type: TABLE; Schema: platform; Owner: -
--

CREATE TABLE platform.workspace_membership (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tenant_id uuid NOT NULL,
    workspace_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role_code text NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    updated_by text,
    comments text,
    role_scope text GENERATED ALWAYS AS ('WORKSPACE'::text) STORED NOT NULL,
    CONSTRAINT workspace_membership_status_check CHECK ((status = ANY (ARRAY['ACTIVE'::text, 'REVOKED'::text])))
);

ALTER TABLE ONLY platform.workspace_membership FORCE ROW LEVEL SECURITY;


--
-- Name: capability capability_code_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.capability
    ADD CONSTRAINT capability_code_key UNIQUE (code);


--
-- Name: capability capability_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.capability
    ADD CONSTRAINT capability_pkey PRIMARY KEY (id);


--
-- Name: chat_agent_inbox chat_agent_inbox_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_inbox
    ADD CONSTRAINT chat_agent_inbox_pkey PRIMARY KEY (tenant_id, inbox_id, user_id);


--
-- Name: chat_agent chat_agent_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent
    ADD CONSTRAINT chat_agent_pkey PRIMARY KEY (tenant_id, user_id);


--
-- Name: chat_agent_session chat_agent_session_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_session
    ADD CONSTRAINT chat_agent_session_pkey PRIMARY KEY (id);


--
-- Name: chat_agent_session chat_agent_session_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_session
    ADD CONSTRAINT chat_agent_session_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: chat_agent_session chat_agent_session_tenant_id_user_id_client_session_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_session
    ADD CONSTRAINT chat_agent_session_tenant_id_user_id_client_session_id_key UNIQUE (tenant_id, user_id, client_session_id);


--
-- Name: chat_assignment chat_assignment_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_assignment
    ADD CONSTRAINT chat_assignment_pkey PRIMARY KEY (id);


--
-- Name: chat_assignment chat_assignment_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_assignment
    ADD CONSTRAINT chat_assignment_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: chat_contact chat_contact_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_contact
    ADD CONSTRAINT chat_contact_pkey PRIMARY KEY (id);


--
-- Name: chat_contact chat_contact_tenant_id_workspace_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_contact
    ADD CONSTRAINT chat_contact_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id);


--
-- Name: chat_conversation chat_conversation_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_conversation
    ADD CONSTRAINT chat_conversation_pkey PRIMARY KEY (id);


--
-- Name: chat_conversation chat_conversation_tenant_id_workspace_id_id_contact_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_conversation
    ADD CONSTRAINT chat_conversation_tenant_id_workspace_id_id_contact_id_key UNIQUE (tenant_id, workspace_id, id, contact_id);


--
-- Name: chat_conversation chat_conversation_tenant_id_workspace_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_conversation
    ADD CONSTRAINT chat_conversation_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id);


--
-- Name: chat_inbox chat_inbox_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_inbox
    ADD CONSTRAINT chat_inbox_pkey PRIMARY KEY (id);


--
-- Name: chat_inbox chat_inbox_tenant_id_workspace_id_code_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_inbox
    ADD CONSTRAINT chat_inbox_tenant_id_workspace_id_code_key UNIQUE (tenant_id, workspace_id, code);


--
-- Name: chat_inbox chat_inbox_tenant_id_workspace_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_inbox
    ADD CONSTRAINT chat_inbox_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id);


--
-- Name: chat_message chat_message_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_message
    ADD CONSTRAINT chat_message_pkey PRIMARY KEY (id);


--
-- Name: chat_message chat_message_tenant_id_conversation_id_conversation_seq_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_message
    ADD CONSTRAINT chat_message_tenant_id_conversation_id_conversation_seq_key UNIQUE (tenant_id, conversation_id, conversation_seq);


--
-- Name: chat_message chat_message_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_message
    ADD CONSTRAINT chat_message_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: chat_outbox chat_outbox_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_outbox
    ADD CONSTRAINT chat_outbox_pkey PRIMARY KEY (id);


--
-- Name: chat_outbox chat_outbox_tenant_id_event_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_outbox
    ADD CONSTRAINT chat_outbox_tenant_id_event_id_key UNIQUE (tenant_id, event_id);


--
-- Name: chat_outbox chat_outbox_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_outbox
    ADD CONSTRAINT chat_outbox_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: chat_participant chat_participant_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_pkey PRIMARY KEY (id);


--
-- Name: chat_participant chat_participant_tenant_id_workspace_id_conversation_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_workspace_id_conversation_id_id_key UNIQUE (tenant_id, workspace_id, conversation_id, id);


--
-- Name: chat_participant chat_participant_tenant_id_workspace_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id);


--
-- Name: chat_pending_work chat_pending_work_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_pending_work
    ADD CONSTRAINT chat_pending_work_pkey PRIMARY KEY (tenant_id, kind);


--
-- Name: chat_queue_entry chat_queue_entry_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_queue_entry
    ADD CONSTRAINT chat_queue_entry_pkey PRIMARY KEY (id);


--
-- Name: chat_queue_entry chat_queue_entry_tenant_id_workspace_id_conversation_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_queue_entry
    ADD CONSTRAINT chat_queue_entry_tenant_id_workspace_id_conversation_id_id_key UNIQUE (tenant_id, workspace_id, conversation_id, id);


--
-- Name: chat_queue_entry chat_queue_entry_tenant_id_workspace_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_queue_entry
    ADD CONSTRAINT chat_queue_entry_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id);


--
-- Name: chat_read_cursor chat_read_cursor_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_read_cursor
    ADD CONSTRAINT chat_read_cursor_pkey PRIMARY KEY (tenant_id, conversation_id, participant_id);


--
-- Name: chat_visitor_session chat_visitor_session_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_visitor_session
    ADD CONSTRAINT chat_visitor_session_pkey PRIMARY KEY (id);


--
-- Name: chat_visitor_session chat_visitor_session_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_visitor_session
    ADD CONSTRAINT chat_visitor_session_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: chat_visitor_session chat_visitor_session_tenant_id_token_hash_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_visitor_session
    ADD CONSTRAINT chat_visitor_session_tenant_id_token_hash_key UNIQUE (tenant_id, token_hash);


--
-- Name: chat_widget_config chat_widget_config_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_config
    ADD CONSTRAINT chat_widget_config_pkey PRIMARY KEY (id);


--
-- Name: chat_widget_config chat_widget_config_tenant_id_widget_site_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_config
    ADD CONSTRAINT chat_widget_config_tenant_id_widget_site_id_key UNIQUE (tenant_id, widget_site_id);


--
-- Name: chat_widget_site chat_widget_site_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_site
    ADD CONSTRAINT chat_widget_site_pkey PRIMARY KEY (id);


--
-- Name: chat_widget_site chat_widget_site_public_key_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_site
    ADD CONSTRAINT chat_widget_site_public_key_key UNIQUE (public_key);


--
-- Name: chat_widget_site chat_widget_site_tenant_id_workspace_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_site
    ADD CONSTRAINT chat_widget_site_tenant_id_workspace_id_id_key UNIQUE (tenant_id, workspace_id, id);


--
-- Name: design_system_directory design_system_directory_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_directory
    ADD CONSTRAINT design_system_directory_pkey PRIMARY KEY (system_id);


--
-- Name: design_system_font design_system_font_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_font
    ADD CONSTRAINT design_system_font_pkey PRIMARY KEY (id);


--
-- Name: design_system_font design_system_font_tenant_id_sha256_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_font
    ADD CONSTRAINT design_system_font_tenant_id_sha256_key UNIQUE (tenant_id, sha256);


--
-- Name: design_system design_system_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system
    ADD CONSTRAINT design_system_pkey PRIMARY KEY (id);


--
-- Name: design_system design_system_system_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system
    ADD CONSTRAINT design_system_system_id_key UNIQUE (system_id);


--
-- Name: design_system design_system_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system
    ADD CONSTRAINT design_system_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: design_system design_system_tenant_id_system_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system
    ADD CONSTRAINT design_system_tenant_id_system_id_key UNIQUE (tenant_id, system_id);


--
-- Name: design_system_version design_system_version_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_version
    ADD CONSTRAINT design_system_version_pkey PRIMARY KEY (id);


--
-- Name: design_system_version design_system_version_tenant_id_design_system_id_version_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_version
    ADD CONSTRAINT design_system_version_tenant_id_design_system_id_version_key UNIQUE (tenant_id, design_system_id, version);


--
-- Name: design_tenant_setting design_tenant_setting_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_tenant_setting
    ADD CONSTRAINT design_tenant_setting_pkey PRIMARY KEY (tenant_id);


--
-- Name: external_identity external_identity_issuer_subject_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.external_identity
    ADD CONSTRAINT external_identity_issuer_subject_key UNIQUE (issuer, subject);


--
-- Name: external_identity external_identity_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.external_identity
    ADD CONSTRAINT external_identity_pkey PRIMARY KEY (id);


--
-- Name: external_identity external_identity_user_id_issuer_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.external_identity
    ADD CONSTRAINT external_identity_user_id_issuer_key UNIQUE (user_id, issuer);


--
-- Name: idempotency_request idempotency_request_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.idempotency_request
    ADD CONSTRAINT idempotency_request_pkey PRIMARY KEY (id);


--
-- Name: idempotency_request idempotency_request_user_id_idempotency_key_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.idempotency_request
    ADD CONSTRAINT idempotency_request_user_id_idempotency_key_key UNIQUE (user_id, idempotency_key);


--
-- Name: organization_membership organization_membership_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT organization_membership_pkey PRIMARY KEY (id);


--
-- Name: organization_membership organization_membership_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT organization_membership_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: organization_membership organization_membership_tenant_id_organization_id_user_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT organization_membership_tenant_id_organization_id_user_id_key UNIQUE (tenant_id, organization_id, user_id);


--
-- Name: organization organization_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization
    ADD CONSTRAINT organization_pkey PRIMARY KEY (id);


--
-- Name: organization organization_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization
    ADD CONSTRAINT organization_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: permission permission_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.permission
    ADD CONSTRAINT permission_pkey PRIMARY KEY (code);


--
-- Name: plan_capability plan_capability_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.plan_capability
    ADD CONSTRAINT plan_capability_pkey PRIMARY KEY (plan_id, capability_id);


--
-- Name: plan plan_id_product_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.plan
    ADD CONSTRAINT plan_id_product_id_key UNIQUE (id, product_id);


--
-- Name: plan plan_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.plan
    ADD CONSTRAINT plan_pkey PRIMARY KEY (id);


--
-- Name: plan plan_product_id_code_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.plan
    ADD CONSTRAINT plan_product_id_code_key UNIQUE (product_id, code);


--
-- Name: platform_user platform_user_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.platform_user
    ADD CONSTRAINT platform_user_pkey PRIMARY KEY (id);


--
-- Name: product product_code_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.product
    ADD CONSTRAINT product_code_key UNIQUE (code);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (id);


--
-- Name: role_permission role_permission_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.role_permission
    ADD CONSTRAINT role_permission_pkey PRIMARY KEY (role_code, permission_code);


--
-- Name: role role_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.role
    ADD CONSTRAINT role_pkey PRIMARY KEY (code);


--
-- Name: subscription subscription_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.subscription
    ADD CONSTRAINT subscription_pkey PRIMARY KEY (id);


--
-- Name: subscription subscription_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.subscription
    ADD CONSTRAINT subscription_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: tenant_audit_event tenant_audit_event_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_audit_event
    ADD CONSTRAINT tenant_audit_event_pkey PRIMARY KEY (id);


--
-- Name: tenant_audit_event tenant_audit_event_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_audit_event
    ADD CONSTRAINT tenant_audit_event_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: tenant_capability_override tenant_capability_override_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_capability_override
    ADD CONSTRAINT tenant_capability_override_pkey PRIMARY KEY (id);


--
-- Name: tenant_capability_override tenant_capability_override_tenant_id_capability_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_capability_override
    ADD CONSTRAINT tenant_capability_override_tenant_id_capability_id_key UNIQUE (tenant_id, capability_id);


--
-- Name: tenant_capability_override tenant_capability_override_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_capability_override
    ADD CONSTRAINT tenant_capability_override_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: tenant_membership tenant_membership_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_membership
    ADD CONSTRAINT tenant_membership_pkey PRIMARY KEY (id);


--
-- Name: tenant_membership tenant_membership_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_membership
    ADD CONSTRAINT tenant_membership_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: tenant_membership tenant_membership_tenant_id_user_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_membership
    ADD CONSTRAINT tenant_membership_tenant_id_user_id_key UNIQUE (tenant_id, user_id);


--
-- Name: tenant_outbox tenant_outbox_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_outbox
    ADD CONSTRAINT tenant_outbox_pkey PRIMARY KEY (id);


--
-- Name: tenant_outbox tenant_outbox_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_outbox
    ADD CONSTRAINT tenant_outbox_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: tenant tenant_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant
    ADD CONSTRAINT tenant_pkey PRIMARY KEY (id);


--
-- Name: tenant_settings tenant_settings_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_settings
    ADD CONSTRAINT tenant_settings_pkey PRIMARY KEY (id);


--
-- Name: tenant_settings tenant_settings_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_settings
    ADD CONSTRAINT tenant_settings_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: tenant_settings tenant_settings_tenant_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_settings
    ADD CONSTRAINT tenant_settings_tenant_id_key UNIQUE (tenant_id);


--
-- Name: tenant tenant_tenant_key_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant
    ADD CONSTRAINT tenant_tenant_key_key UNIQUE (tenant_key);


--
-- Name: role uq_role_code_scope; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.role
    ADD CONSTRAINT uq_role_code_scope UNIQUE (code, scope);


--
-- Name: workspace_membership workspace_membership_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT workspace_membership_pkey PRIMARY KEY (id);


--
-- Name: workspace_membership workspace_membership_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT workspace_membership_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: workspace_membership workspace_membership_tenant_id_workspace_id_user_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT workspace_membership_tenant_id_workspace_id_user_id_key UNIQUE (tenant_id, workspace_id, user_id);


--
-- Name: workspace workspace_pkey; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace
    ADD CONSTRAINT workspace_pkey PRIMARY KEY (id);


--
-- Name: workspace workspace_tenant_id_id_key; Type: CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace
    ADD CONSTRAINT workspace_tenant_id_id_key UNIQUE (tenant_id, id);


--
-- Name: ix_audit_tenant_time; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_audit_tenant_time ON platform.tenant_audit_event USING btree (tenant_id, created_at DESC);


--
-- Name: ix_chat_agent_session_lease; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_agent_session_lease ON platform.chat_agent_session USING btree (tenant_id, lease_expires_at) WHERE (status = 'CONNECTED'::text);


--
-- Name: ix_chat_assignment_agent; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_assignment_agent ON platform.chat_assignment USING btree (tenant_id, agent_user_id, status);


--
-- Name: ix_chat_assignment_expiry; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_assignment_expiry ON platform.chat_assignment USING btree (tenant_id, offer_expires_at) WHERE (status = 'OFFERED'::text);


--
-- Name: ix_chat_conversation_contact; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_conversation_contact ON platform.chat_conversation USING btree (tenant_id, contact_id, last_message_at DESC, id DESC);


--
-- Name: ix_chat_conversation_inbox; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_conversation_inbox ON platform.chat_conversation USING btree (tenant_id, inbox_id, lifecycle, last_message_at DESC, id DESC);


--
-- Name: ix_chat_conversation_workspace_created; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_conversation_workspace_created ON platform.chat_conversation USING btree (tenant_id, workspace_id, created_at);


--
-- Name: ix_chat_outbox_due; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_outbox_due ON platform.chat_outbox USING btree (tenant_id, next_attempt_at, created_at) WHERE (status = ANY (ARRAY['PENDING'::text, 'PROCESSING'::text]));


--
-- Name: ix_chat_pending_work_due; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_pending_work_due ON platform.chat_pending_work USING btree (kind, due_at);


--
-- Name: ix_chat_queue_entry_dispatch; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_queue_entry_dispatch ON platform.chat_queue_entry USING btree (tenant_id, inbox_id, queued_at, id) WHERE (status = 'WAITING'::text);


--
-- Name: ix_chat_visitor_session_contact; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_chat_visitor_session_contact ON platform.chat_visitor_session USING btree (tenant_id, contact_id, widget_site_id);


--
-- Name: ix_design_system_directory_tenant; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_design_system_directory_tenant ON platform.design_system_directory USING btree (tenant_id);


--
-- Name: ix_design_system_directory_tenant_key; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_design_system_directory_tenant_key ON platform.design_system_directory USING btree (tenant_key) WHERE published;


--
-- Name: ix_design_system_version_list; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_design_system_version_list ON platform.design_system_version USING btree (tenant_id, design_system_id, published_at DESC);


--
-- Name: ix_org_tenant; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_org_tenant ON platform.organization USING btree (tenant_id);


--
-- Name: ix_organization_member_user; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_organization_member_user ON platform.organization_membership USING btree (tenant_id, user_id);


--
-- Name: ix_outbox_pending; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_outbox_pending ON platform.tenant_outbox USING btree (created_at) WHERE (published_at IS NULL);


--
-- Name: ix_platform_user_email; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_platform_user_email ON platform.platform_user USING btree (lower(email) text_pattern_ops);


--
-- Name: ix_tenant_member_user; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_tenant_member_user ON platform.tenant_membership USING btree (user_id, tenant_id);


--
-- Name: ix_tenant_status_created; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_tenant_status_created ON platform.tenant USING btree (status, created_at DESC);


--
-- Name: ix_workspace_member_user; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_workspace_member_user ON platform.workspace_membership USING btree (tenant_id, user_id);


--
-- Name: ix_workspace_tenant_org; Type: INDEX; Schema: platform; Owner: -
--

CREATE INDEX ix_workspace_tenant_org ON platform.workspace USING btree (tenant_id, organization_id);


--
-- Name: uq_chat_assignment_current; Type: INDEX; Schema: platform; Owner: -
--

CREATE UNIQUE INDEX uq_chat_assignment_current ON platform.chat_assignment USING btree (tenant_id, conversation_id) WHERE (status = ANY (ARRAY['OFFERED'::text, 'ACTIVE'::text]));


--
-- Name: uq_chat_contact_user; Type: INDEX; Schema: platform; Owner: -
--

CREATE UNIQUE INDEX uq_chat_contact_user ON platform.chat_contact USING btree (tenant_id, workspace_id, platform_user_id) WHERE (platform_user_id IS NOT NULL);


--
-- Name: uq_chat_message_client_id; Type: INDEX; Schema: platform; Owner: -
--

CREATE UNIQUE INDEX uq_chat_message_client_id ON platform.chat_message USING btree (tenant_id, conversation_id, participant_id, client_message_id) WHERE (client_message_id IS NOT NULL);


--
-- Name: uq_chat_participant_contact; Type: INDEX; Schema: platform; Owner: -
--

CREATE UNIQUE INDEX uq_chat_participant_contact ON platform.chat_participant USING btree (tenant_id, conversation_id, contact_id) WHERE (contact_id IS NOT NULL);


--
-- Name: uq_chat_participant_user; Type: INDEX; Schema: platform; Owner: -
--

CREATE UNIQUE INDEX uq_chat_participant_user ON platform.chat_participant USING btree (tenant_id, conversation_id, user_id) WHERE (user_id IS NOT NULL);


--
-- Name: uq_chat_queue_entry_current; Type: INDEX; Schema: platform; Owner: -
--

CREATE UNIQUE INDEX uq_chat_queue_entry_current ON platform.chat_queue_entry USING btree (tenant_id, conversation_id) WHERE (status = ANY (ARRAY['WAITING'::text, 'OFFERED'::text]));


--
-- Name: uq_subscription_current; Type: INDEX; Schema: platform; Owner: -
--

CREATE UNIQUE INDEX uq_subscription_current ON platform.subscription USING btree (tenant_id, product_id) WHERE (status = ANY (ARRAY['TRIAL'::text, 'ACTIVE'::text, 'PAST_DUE'::text]));


--
-- Name: ux_design_system_one_default; Type: INDEX; Schema: platform; Owner: -
--

CREATE UNIQUE INDEX ux_design_system_one_default ON platform.design_system USING btree (tenant_id) WHERE (is_default AND (deleted_at IS NULL));


--
-- Name: chat_agent_inbox chat_agent_inbox_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_inbox
    ADD CONSTRAINT chat_agent_inbox_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_agent_inbox chat_agent_inbox_tenant_id_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_inbox
    ADD CONSTRAINT chat_agent_inbox_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.chat_agent(tenant_id, user_id);


--
-- Name: chat_agent_inbox chat_agent_inbox_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_inbox
    ADD CONSTRAINT chat_agent_inbox_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_agent_inbox chat_agent_inbox_tenant_id_workspace_id_inbox_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_inbox
    ADD CONSTRAINT chat_agent_inbox_tenant_id_workspace_id_inbox_id_fkey FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, workspace_id, id);


--
-- Name: chat_agent_inbox chat_agent_inbox_tenant_id_workspace_id_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_inbox
    ADD CONSTRAINT chat_agent_inbox_tenant_id_workspace_id_user_id_fkey FOREIGN KEY (tenant_id, workspace_id, user_id) REFERENCES platform.workspace_membership(tenant_id, workspace_id, user_id);


--
-- Name: chat_agent_session chat_agent_session_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_session
    ADD CONSTRAINT chat_agent_session_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_agent_session chat_agent_session_tenant_id_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent_session
    ADD CONSTRAINT chat_agent_session_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.chat_agent(tenant_id, user_id);


--
-- Name: chat_agent chat_agent_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent
    ADD CONSTRAINT chat_agent_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_agent chat_agent_tenant_id_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_agent
    ADD CONSTRAINT chat_agent_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership(tenant_id, user_id);


--
-- Name: chat_assignment chat_assignment_tenant_id_agent_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_assignment
    ADD CONSTRAINT chat_assignment_tenant_id_agent_user_id_fkey FOREIGN KEY (tenant_id, agent_user_id) REFERENCES platform.chat_agent(tenant_id, user_id);


--
-- Name: chat_assignment chat_assignment_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_assignment
    ADD CONSTRAINT chat_assignment_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_assignment chat_assignment_tenant_id_workspace_id_agent_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_assignment
    ADD CONSTRAINT chat_assignment_tenant_id_workspace_id_agent_user_id_fkey FOREIGN KEY (tenant_id, workspace_id, agent_user_id) REFERENCES platform.workspace_membership(tenant_id, workspace_id, user_id);


--
-- Name: chat_assignment chat_assignment_tenant_id_workspace_id_conversation_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_assignment
    ADD CONSTRAINT chat_assignment_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id);


--
-- Name: chat_assignment chat_assignment_tenant_id_workspace_id_conversation_id_que_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_assignment
    ADD CONSTRAINT chat_assignment_tenant_id_workspace_id_conversation_id_que_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id, queue_entry_id) REFERENCES platform.chat_queue_entry(tenant_id, workspace_id, conversation_id, id);


--
-- Name: chat_assignment chat_assignment_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_assignment
    ADD CONSTRAINT chat_assignment_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_contact chat_contact_platform_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_contact
    ADD CONSTRAINT chat_contact_platform_user_id_fkey FOREIGN KEY (platform_user_id) REFERENCES platform.platform_user(id);


--
-- Name: chat_contact chat_contact_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_contact
    ADD CONSTRAINT chat_contact_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_contact chat_contact_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_contact
    ADD CONSTRAINT chat_contact_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_conversation chat_conversation_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_conversation
    ADD CONSTRAINT chat_conversation_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_conversation chat_conversation_tenant_id_workspace_id_contact_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_conversation
    ADD CONSTRAINT chat_conversation_tenant_id_workspace_id_contact_id_fkey FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact(tenant_id, workspace_id, id);


--
-- Name: chat_conversation chat_conversation_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_conversation
    ADD CONSTRAINT chat_conversation_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_conversation chat_conversation_tenant_id_workspace_id_inbox_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_conversation
    ADD CONSTRAINT chat_conversation_tenant_id_workspace_id_inbox_id_fkey FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, workspace_id, id);


--
-- Name: chat_inbox chat_inbox_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_inbox
    ADD CONSTRAINT chat_inbox_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_inbox chat_inbox_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_inbox
    ADD CONSTRAINT chat_inbox_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_message chat_message_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_message
    ADD CONSTRAINT chat_message_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_message chat_message_tenant_id_workspace_id_conversation_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_message
    ADD CONSTRAINT chat_message_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id);


--
-- Name: chat_message chat_message_tenant_id_workspace_id_conversation_id_partic_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_message
    ADD CONSTRAINT chat_message_tenant_id_workspace_id_conversation_id_partic_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id, participant_id) REFERENCES platform.chat_participant(tenant_id, workspace_id, conversation_id, id);


--
-- Name: chat_message chat_message_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_message
    ADD CONSTRAINT chat_message_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_outbox chat_outbox_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_outbox
    ADD CONSTRAINT chat_outbox_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_participant chat_participant_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_participant chat_participant_tenant_id_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership(tenant_id, user_id);


--
-- Name: chat_participant chat_participant_tenant_id_workspace_id_contact_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_workspace_id_contact_id_fkey FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact(tenant_id, workspace_id, id);


--
-- Name: chat_participant chat_participant_tenant_id_workspace_id_conversation_id_co_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_workspace_id_conversation_id_co_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id, contact_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id, contact_id);


--
-- Name: chat_participant chat_participant_tenant_id_workspace_id_conversation_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id);


--
-- Name: chat_participant chat_participant_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_participant chat_participant_tenant_id_workspace_id_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_participant
    ADD CONSTRAINT chat_participant_tenant_id_workspace_id_user_id_fkey FOREIGN KEY (tenant_id, workspace_id, user_id) REFERENCES platform.workspace_membership(tenant_id, workspace_id, user_id);


--
-- Name: chat_pending_work chat_pending_work_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_pending_work
    ADD CONSTRAINT chat_pending_work_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_queue_entry chat_queue_entry_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_queue_entry
    ADD CONSTRAINT chat_queue_entry_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_queue_entry chat_queue_entry_tenant_id_last_declined_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_queue_entry
    ADD CONSTRAINT chat_queue_entry_tenant_id_last_declined_user_id_fkey FOREIGN KEY (tenant_id, last_declined_user_id) REFERENCES platform.chat_agent(tenant_id, user_id);


--
-- Name: chat_queue_entry chat_queue_entry_tenant_id_workspace_id_conversation_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_queue_entry
    ADD CONSTRAINT chat_queue_entry_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id);


--
-- Name: chat_queue_entry chat_queue_entry_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_queue_entry
    ADD CONSTRAINT chat_queue_entry_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_queue_entry chat_queue_entry_tenant_id_workspace_id_inbox_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_queue_entry
    ADD CONSTRAINT chat_queue_entry_tenant_id_workspace_id_inbox_id_fkey FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, workspace_id, id);


--
-- Name: chat_read_cursor chat_read_cursor_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_read_cursor
    ADD CONSTRAINT chat_read_cursor_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_read_cursor chat_read_cursor_tenant_id_workspace_id_conversation_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_read_cursor
    ADD CONSTRAINT chat_read_cursor_tenant_id_workspace_id_conversation_id_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id) REFERENCES platform.chat_conversation(tenant_id, workspace_id, id);


--
-- Name: chat_read_cursor chat_read_cursor_tenant_id_workspace_id_conversation_id_pa_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_read_cursor
    ADD CONSTRAINT chat_read_cursor_tenant_id_workspace_id_conversation_id_pa_fkey FOREIGN KEY (tenant_id, workspace_id, conversation_id, participant_id) REFERENCES platform.chat_participant(tenant_id, workspace_id, conversation_id, id);


--
-- Name: chat_read_cursor chat_read_cursor_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_read_cursor
    ADD CONSTRAINT chat_read_cursor_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_visitor_session chat_visitor_session_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_visitor_session
    ADD CONSTRAINT chat_visitor_session_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_visitor_session chat_visitor_session_tenant_id_workspace_id_contact_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_visitor_session
    ADD CONSTRAINT chat_visitor_session_tenant_id_workspace_id_contact_id_fkey FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact(tenant_id, workspace_id, id);


--
-- Name: chat_visitor_session chat_visitor_session_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_visitor_session
    ADD CONSTRAINT chat_visitor_session_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_visitor_session chat_visitor_session_tenant_id_workspace_id_widget_site_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_visitor_session
    ADD CONSTRAINT chat_visitor_session_tenant_id_workspace_id_widget_site_id_fkey FOREIGN KEY (tenant_id, workspace_id, widget_site_id) REFERENCES platform.chat_widget_site(tenant_id, workspace_id, id);


--
-- Name: chat_widget_config chat_widget_config_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_config
    ADD CONSTRAINT chat_widget_config_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_widget_config chat_widget_config_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_config
    ADD CONSTRAINT chat_widget_config_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_widget_config chat_widget_config_tenant_id_workspace_id_widget_site_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_config
    ADD CONSTRAINT chat_widget_config_tenant_id_workspace_id_widget_site_id_fkey FOREIGN KEY (tenant_id, workspace_id, widget_site_id) REFERENCES platform.chat_widget_site(tenant_id, workspace_id, id);


--
-- Name: chat_widget_site chat_widget_site_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_site
    ADD CONSTRAINT chat_widget_site_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: chat_widget_site chat_widget_site_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_site
    ADD CONSTRAINT chat_widget_site_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: chat_widget_site chat_widget_site_tenant_id_workspace_id_inbox_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.chat_widget_site
    ADD CONSTRAINT chat_widget_site_tenant_id_workspace_id_inbox_id_fkey FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, workspace_id, id);


--
-- Name: design_system_directory design_system_directory_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_directory
    ADD CONSTRAINT design_system_directory_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: design_system_directory design_system_directory_tenant_id_system_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_directory
    ADD CONSTRAINT design_system_directory_tenant_id_system_id_fkey FOREIGN KEY (tenant_id, system_id) REFERENCES platform.design_system(tenant_id, system_id);


--
-- Name: design_system_font design_system_font_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_font
    ADD CONSTRAINT design_system_font_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: design_system design_system_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system
    ADD CONSTRAINT design_system_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: design_system_version design_system_version_tenant_id_design_system_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_version
    ADD CONSTRAINT design_system_version_tenant_id_design_system_id_fkey FOREIGN KEY (tenant_id, design_system_id) REFERENCES platform.design_system(tenant_id, id);


--
-- Name: design_system_version design_system_version_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system_version
    ADD CONSTRAINT design_system_version_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: design_tenant_setting design_tenant_setting_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_tenant_setting
    ADD CONSTRAINT design_tenant_setting_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: external_identity external_identity_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.external_identity
    ADD CONSTRAINT external_identity_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user(id);


--
-- Name: design_system fk_design_system_current_version; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.design_system
    ADD CONSTRAINT fk_design_system_current_version FOREIGN KEY (tenant_id, id, current_version) REFERENCES platform.design_system_version(tenant_id, design_system_id, version);


--
-- Name: organization_membership fk_organization_membership_role_scope; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT fk_organization_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role(code, scope);


--
-- Name: tenant_membership fk_tenant_membership_role_scope; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_membership
    ADD CONSTRAINT fk_tenant_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role(code, scope);


--
-- Name: workspace_membership fk_workspace_membership_role_scope; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT fk_workspace_membership_role_scope FOREIGN KEY (role_code, role_scope) REFERENCES platform.role(code, scope);


--
-- Name: idempotency_request idempotency_request_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.idempotency_request
    ADD CONSTRAINT idempotency_request_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user(id);


--
-- Name: organization_membership organization_membership_role_code_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT organization_membership_role_code_fkey FOREIGN KEY (role_code) REFERENCES platform.role(code);


--
-- Name: organization_membership organization_membership_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT organization_membership_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: organization_membership organization_membership_tenant_id_organization_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT organization_membership_tenant_id_organization_id_fkey FOREIGN KEY (tenant_id, organization_id) REFERENCES platform.organization(tenant_id, id);


--
-- Name: organization_membership organization_membership_tenant_id_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT organization_membership_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership(tenant_id, user_id);


--
-- Name: organization_membership organization_membership_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization_membership
    ADD CONSTRAINT organization_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user(id);


--
-- Name: organization organization_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.organization
    ADD CONSTRAINT organization_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: plan_capability plan_capability_capability_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.plan_capability
    ADD CONSTRAINT plan_capability_capability_id_fkey FOREIGN KEY (capability_id) REFERENCES platform.capability(id);


--
-- Name: plan_capability plan_capability_plan_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.plan_capability
    ADD CONSTRAINT plan_capability_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES platform.plan(id);


--
-- Name: plan plan_product_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.plan
    ADD CONSTRAINT plan_product_id_fkey FOREIGN KEY (product_id) REFERENCES platform.product(id);


--
-- Name: role_permission role_permission_permission_code_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.role_permission
    ADD CONSTRAINT role_permission_permission_code_fkey FOREIGN KEY (permission_code) REFERENCES platform.permission(code);


--
-- Name: role_permission role_permission_role_code_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.role_permission
    ADD CONSTRAINT role_permission_role_code_fkey FOREIGN KEY (role_code) REFERENCES platform.role(code);


--
-- Name: subscription subscription_plan_id_product_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.subscription
    ADD CONSTRAINT subscription_plan_id_product_id_fkey FOREIGN KEY (plan_id, product_id) REFERENCES platform.plan(id, product_id);


--
-- Name: subscription subscription_product_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.subscription
    ADD CONSTRAINT subscription_product_id_fkey FOREIGN KEY (product_id) REFERENCES platform.product(id);


--
-- Name: subscription subscription_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.subscription
    ADD CONSTRAINT subscription_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: tenant_audit_event tenant_audit_event_actor_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_audit_event
    ADD CONSTRAINT tenant_audit_event_actor_user_id_fkey FOREIGN KEY (actor_user_id) REFERENCES platform.platform_user(id);


--
-- Name: tenant_audit_event tenant_audit_event_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_audit_event
    ADD CONSTRAINT tenant_audit_event_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: tenant_capability_override tenant_capability_override_capability_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_capability_override
    ADD CONSTRAINT tenant_capability_override_capability_id_fkey FOREIGN KEY (capability_id) REFERENCES platform.capability(id);


--
-- Name: tenant_capability_override tenant_capability_override_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_capability_override
    ADD CONSTRAINT tenant_capability_override_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: tenant_membership tenant_membership_role_code_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_membership
    ADD CONSTRAINT tenant_membership_role_code_fkey FOREIGN KEY (role_code) REFERENCES platform.role(code);


--
-- Name: tenant_membership tenant_membership_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_membership
    ADD CONSTRAINT tenant_membership_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: tenant_membership tenant_membership_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_membership
    ADD CONSTRAINT tenant_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user(id);


--
-- Name: tenant_outbox tenant_outbox_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_outbox
    ADD CONSTRAINT tenant_outbox_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: tenant_settings tenant_settings_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.tenant_settings
    ADD CONSTRAINT tenant_settings_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: workspace_membership workspace_membership_role_code_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT workspace_membership_role_code_fkey FOREIGN KEY (role_code) REFERENCES platform.role(code);


--
-- Name: workspace_membership workspace_membership_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT workspace_membership_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: workspace_membership workspace_membership_tenant_id_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT workspace_membership_tenant_id_user_id_fkey FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership(tenant_id, user_id);


--
-- Name: workspace_membership workspace_membership_tenant_id_workspace_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT workspace_membership_tenant_id_workspace_id_fkey FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id);


--
-- Name: workspace_membership workspace_membership_user_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace_membership
    ADD CONSTRAINT workspace_membership_user_id_fkey FOREIGN KEY (user_id) REFERENCES platform.platform_user(id);


--
-- Name: workspace workspace_tenant_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace
    ADD CONSTRAINT workspace_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES platform.tenant(id);


--
-- Name: workspace workspace_tenant_id_organization_id_fkey; Type: FK CONSTRAINT; Schema: platform; Owner: -
--

ALTER TABLE ONLY platform.workspace
    ADD CONSTRAINT workspace_tenant_id_organization_id_fkey FOREIGN KEY (tenant_id, organization_id) REFERENCES platform.organization(tenant_id, id);


--
-- Name: chat_agent; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_agent ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_agent_inbox; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_agent_inbox ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_agent_session; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_agent_session ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_assignment; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_assignment ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_contact; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_contact ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_conversation; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_conversation ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_inbox; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_inbox ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_message; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_message ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_outbox; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_outbox ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_participant; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_participant ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_pending_work; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_pending_work ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_queue_entry; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_queue_entry ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_read_cursor; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_read_cursor ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_visitor_session; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_visitor_session ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_widget_config; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_widget_config ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_widget_site; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.chat_widget_site ENABLE ROW LEVEL SECURITY;

--
-- Name: design_system; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.design_system ENABLE ROW LEVEL SECURITY;

--
-- Name: design_system_directory; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.design_system_directory ENABLE ROW LEVEL SECURITY;

--
-- Name: design_system_font; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.design_system_font ENABLE ROW LEVEL SECURITY;

--
-- Name: design_system_version; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.design_system_version ENABLE ROW LEVEL SECURITY;

--
-- Name: design_tenant_setting; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.design_tenant_setting ENABLE ROW LEVEL SECURITY;

--
-- Name: idempotency_request; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.idempotency_request ENABLE ROW LEVEL SECURITY;

--
-- Name: tenant member_read; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY member_read ON platform.tenant FOR SELECT USING (((NULLIF(current_setting('app.tenant_id'::text, true), ''::text) IS NULL) AND (EXISTS ( SELECT 1
   FROM platform.tenant_membership m
  WHERE ((m.tenant_id = tenant.id) AND (m.user_id = (NULLIF(current_setting('app.user_id'::text, true), ''::text))::uuid) AND (m.status = 'ACTIVE'::text))))));


--
-- Name: organization; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.organization ENABLE ROW LEVEL SECURITY;

--
-- Name: organization_membership; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.organization_membership ENABLE ROW LEVEL SECURITY;

--
-- Name: tenant_membership own_memberships; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY own_memberships ON platform.tenant_membership FOR SELECT USING (((NULLIF(current_setting('app.tenant_id'::text, true), ''::text) IS NULL) AND (user_id = (NULLIF(current_setting('app.user_id'::text, true), ''::text))::uuid)));


--
-- Name: idempotency_request own_requests; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY own_requests ON platform.idempotency_request USING ((user_id = (NULLIF(current_setting('app.user_id'::text, true), ''::text))::uuid)) WITH CHECK ((user_id = (NULLIF(current_setting('app.user_id'::text, true), ''::text))::uuid));


--
-- Name: subscription platform_admin_read; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY platform_admin_read ON platform.subscription FOR SELECT USING (((NULLIF(current_setting('app.tenant_id'::text, true), ''::text) IS NULL) AND (current_setting('app.platform_admin'::text, true) = 'on'::text)));


--
-- Name: tenant platform_admin_read; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY platform_admin_read ON platform.tenant FOR SELECT USING (((NULLIF(current_setting('app.tenant_id'::text, true), ''::text) IS NULL) AND (current_setting('app.platform_admin'::text, true) = 'on'::text)));


--
-- Name: tenant_audit_event platform_admin_read; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY platform_admin_read ON platform.tenant_audit_event FOR SELECT USING (((NULLIF(current_setting('app.tenant_id'::text, true), ''::text) IS NULL) AND (current_setting('app.platform_admin'::text, true) = 'on'::text)));


--
-- Name: tenant_membership platform_admin_read; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY platform_admin_read ON platform.tenant_membership FOR SELECT USING (((NULLIF(current_setting('app.tenant_id'::text, true), ''::text) IS NULL) AND (current_setting('app.platform_admin'::text, true) = 'on'::text)));


--
-- Name: design_system_directory public_lookup; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY public_lookup ON platform.design_system_directory FOR SELECT USING (((NULLIF(current_setting('app.tenant_id'::text, true), ''::text) IS NULL) AND published));


--
-- Name: subscription; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.subscription ENABLE ROW LEVEL SECURITY;

--
-- Name: tenant; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.tenant ENABLE ROW LEVEL SECURITY;

--
-- Name: tenant_audit_event; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.tenant_audit_event ENABLE ROW LEVEL SECURITY;

--
-- Name: tenant_capability_override; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.tenant_capability_override ENABLE ROW LEVEL SECURITY;

--
-- Name: tenant_membership; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.tenant_membership ENABLE ROW LEVEL SECURITY;

--
-- Name: tenant_outbox; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.tenant_outbox ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_agent tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_agent USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_agent_inbox tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_agent_inbox USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_agent_session tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_agent_session USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_assignment tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_assignment USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_contact tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_contact USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_conversation tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_conversation USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_inbox tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_inbox USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_message tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_message USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_outbox tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_outbox USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_participant tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_participant USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_pending_work tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_pending_work USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_queue_entry tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_queue_entry USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_read_cursor tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_read_cursor USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_visitor_session tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_visitor_session USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_widget_config tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_widget_config USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: chat_widget_site tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.chat_widget_site USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: design_system tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.design_system USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: design_system_directory tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.design_system_directory USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: design_system_font tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.design_system_font USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: design_system_version tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.design_system_version USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: design_tenant_setting tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.design_tenant_setting USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: organization tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.organization USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: organization_membership tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.organization_membership USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: subscription tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.subscription USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: tenant tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.tenant USING ((id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: tenant_audit_event tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.tenant_audit_event USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: tenant_capability_override tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.tenant_capability_override USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: tenant_membership tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.tenant_membership USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: tenant_outbox tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.tenant_outbox USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: tenant_settings tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.tenant_settings USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: workspace tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.workspace USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: workspace_membership tenant_scope; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY tenant_scope ON platform.workspace_membership USING ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid)) WITH CHECK ((tenant_id = (NULLIF(current_setting('app.tenant_id'::text, true), ''::text))::uuid));


--
-- Name: tenant_settings; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.tenant_settings ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_pending_work unscoped_read; Type: POLICY; Schema: platform; Owner: -
--

CREATE POLICY unscoped_read ON platform.chat_pending_work FOR SELECT USING ((NULLIF(current_setting('app.tenant_id'::text, true), ''::text) IS NULL));


--
-- Name: workspace; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.workspace ENABLE ROW LEVEL SECURITY;

--
-- Name: workspace_membership; Type: ROW SECURITY; Schema: platform; Owner: -
--

ALTER TABLE platform.workspace_membership ENABLE ROW LEVEL SECURITY;

--
-- PostgreSQL database dump complete
--
