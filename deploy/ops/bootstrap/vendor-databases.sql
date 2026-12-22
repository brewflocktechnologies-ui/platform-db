-- Databases for third-party services of the platform stack (Keycloak, Unleash, Langfuse, LiteLLM). Run as the database admin,
-- like roles.sql. Each service owns its database and creates its own tables; none of them touches the
-- application database. Idempotent. A database is created only when its password is passed:
--   psql ... -v keycloak_password="$KC_PW" -v unleash_password="$UNLEASH_PW" -v langfuse_password="$LF_PW" \
--     -f ops/bootstrap/vendor-databases.sql
-- An `openfga` database made by an earlier version of this file is left as it is (platform-infra ADR 0003).

\set ON_ERROR_STOP on

\if :{?keycloak_password}
SELECT 'CREATE ROLE keycloak LOGIN' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'keycloak')\gexec
ALTER ROLE keycloak PASSWORD :'keycloak_password';
SELECT 'CREATE DATABASE keycloak OWNER keycloak' WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'keycloak')\gexec
REVOKE CONNECT, TEMPORARY ON DATABASE keycloak FROM PUBLIC;
\endif

\if :{?unleash_password}
SELECT 'CREATE ROLE unleash LOGIN' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'unleash')\gexec
ALTER ROLE unleash PASSWORD :'unleash_password';
SELECT 'CREATE DATABASE unleash OWNER unleash' WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'unleash')\gexec
REVOKE CONNECT, TEMPORARY ON DATABASE unleash FROM PUBLIC;
\endif

-- Langfuse (traces of the AI agent service, AI/platform-aiagent): its own tables in schema public of its
-- own database. It needs PostgreSQL 15 or later and a server in UTC.
\if :{?langfuse_password}
SELECT 'CREATE ROLE langfuse LOGIN' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'langfuse')\gexec
ALTER ROLE langfuse PASSWORD :'langfuse_password';
SELECT 'CREATE DATABASE langfuse OWNER langfuse' WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'langfuse')\gexec
REVOKE CONNECT, TEMPORARY ON DATABASE langfuse FROM PUBLIC;
\endif

-- LiteLLM (the model gateway of the AI agent service, AI/platform-aiagent): needed only when tenants give
-- their own provider keys, which the gateway keeps in its own database, encrypted with its salt key.
\if :{?litellm_password}
SELECT 'CREATE ROLE litellm LOGIN' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'litellm')\gexec
ALTER ROLE litellm PASSWORD :'litellm_password';
SELECT 'CREATE DATABASE litellm OWNER litellm' WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'litellm')\gexec
REVOKE CONNECT, TEMPORARY ON DATABASE litellm FROM PUBLIC;
\endif

-- Keep those service roles out of the application database: by default anyone may connect to a database.
SELECT format('REVOKE CONNECT, TEMPORARY ON DATABASE %I FROM PUBLIC', current_database())\gexec
SELECT format('GRANT CONNECT, TEMPORARY ON DATABASE %I TO %I', current_database(), rolname)
  FROM pg_roles WHERE rolname IN ('platform_app', 'platform_migrator', 'platform_monitor', 'agent_app')\gexec
