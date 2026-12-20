-- One-time bootstrap per database. Run as the database admin (superuser), NOT via Flyway.
-- Flyway cannot create roles, and role setup must not be part of the versioned migration history.
--
-- Usage (password passed in, never stored in this file):
--   psql "postgresql://<admin>@<host>:5432/<db>" -v ON_ERROR_STOP=1 \
--        -v migrator_password="$MIGRATOR_PW" -v app_password="$APP_PW" -f ops/bootstrap/roles.sql
--
-- Optional: -v monitor_password="$MONITOR_PW" also creates the read-only platform_monitor role (section 6).
-- Optional: -v agent_password="$AGENT_PW" also creates agent_app, the login of the AI agent service (section 7).
--
-- Idempotent: safe to re-run; it creates missing roles and resets their passwords.

\set ON_ERROR_STOP on

-- 1. Roles
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'platform_migrator') THEN
        CREATE ROLE platform_migrator LOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'platform_app') THEN
        CREATE ROLE platform_app LOGIN;
    END IF;
END
$$;

ALTER ROLE platform_migrator PASSWORD :'migrator_password';
ALTER ROLE platform_app PASSWORD :'app_password';

-- 2. Schema owned by the migrator, so only it can create or alter objects.
-- The migrator needs CREATE on the database: V1.1 runs CREATE SCHEMA IF NOT EXISTS, which checks this even when the schema exists.
DO $$
BEGIN
    EXECUTE format('GRANT CREATE ON DATABASE %I TO platform_migrator', current_database());
END
$$;
CREATE SCHEMA IF NOT EXISTS platform AUTHORIZATION platform_migrator;

-- Flyway history tables are created in the default schema (public).
-- PostgreSQL 15+ no longer grants CREATE on public by default, so grant it to the migrator only.
GRANT CREATE ON SCHEMA public TO platform_migrator;

-- 3. App access: data only, no DDL. Table rights belong to platform_app_rw and are granted table by table in
-- the migrations. platform_app, the login, is a member of it.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'platform_app_rw') THEN
        CREATE ROLE platform_app_rw NOLOGIN NOBYPASSRLS;
    END IF;
END
$$;
GRANT platform_app_rw TO platform_app;
GRANT USAGE ON SCHEMA platform TO platform_app_rw;

-- 4. An earlier version of this file gave platform_app every table: take that back.
REVOKE ALL ON ALL TABLES IN SCHEMA platform FROM platform_app;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA platform FROM platform_app;
ALTER DEFAULT PRIVILEGES FOR ROLE platform_migrator IN SCHEMA platform REVOKE ALL ON TABLES FROM platform_app;
ALTER DEFAULT PRIVILEGES FOR ROLE platform_migrator IN SCHEMA platform REVOKE ALL ON SEQUENCES FROM platform_app;

-- 5. Limits for the app role's sessions. They apply to sessions opened after this runs, so restart
--    the application (or recycle its pool) afterwards. The migrator keeps the unlimited defaults.
--    statement_timeout: must stay below the application's JDBC socketTimeout. Confirm the application's
--    value before applying this file; it is not checked in this repo.
--    lock_timeout: a request waiting on a row lock fails fast instead of queueing behind a long transaction.
--    idle_in_transaction_session_timeout: a forgotten open transaction cannot hold locks or block vacuum.
ALTER ROLE platform_app SET statement_timeout = '60s';
ALTER ROLE platform_app SET lock_timeout = '10s';
ALTER ROLE platform_app SET idle_in_transaction_session_timeout = '60s';

-- 6. Monitoring role, created only when a password is passed (-v monitor_password=...). It reads server
--    statistics through pg_monitor and has no access to the platform schema.
\if :{?monitor_password}
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'platform_monitor') THEN
        CREATE ROLE platform_monitor LOGIN CONNECTION LIMIT 5;
    END IF;
END
$$;
ALTER ROLE platform_monitor PASSWORD :'monitor_password';
GRANT pg_monitor TO platform_monitor;
\endif

-- 7. The AI agent service (AI/platform-aiagent), created only when a password is passed (-v agent_password=...).
--    Its own login, not platform_app: it alone reads and writes schema agent, and has no right on schema
--    platform (it enters a tenant through agent.enter_tenant). Table rights belong to agent_app_rw and are
--    granted table by table in the migrations. Same session limits as platform_app.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'agent_app_rw') THEN
        CREATE ROLE agent_app_rw NOLOGIN NOBYPASSRLS;
    END IF;
END
$$;
\if :{?agent_password}
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'agent_app') THEN
        CREATE ROLE agent_app LOGIN NOBYPASSRLS;
    END IF;
END
$$;
ALTER ROLE agent_app PASSWORD :'agent_password';
GRANT agent_app_rw TO agent_app;
ALTER ROLE agent_app SET statement_timeout = '60s';
ALTER ROLE agent_app SET lock_timeout = '10s';
ALTER ROLE agent_app SET idle_in_transaction_session_timeout = '60s';
DO $$
BEGIN
    EXECUTE format('GRANT CONNECT ON DATABASE %I TO agent_app', current_database());
END
$$;
\endif
