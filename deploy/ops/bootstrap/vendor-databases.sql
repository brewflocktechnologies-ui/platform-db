-- Databases for third-party services of the platform stack (Keycloak, OpenFGA). Run as the database admin,
-- like roles.sql. Each service owns its database and creates its own tables; none of them touches the
-- application database. Idempotent. A database is created only when its password is passed:
--   psql ... -v keycloak_password="$KC_PW" -v openfga_password="$FGA_PW" -f ops/bootstrap/vendor-databases.sql

\set ON_ERROR_STOP on

\if :{?keycloak_password}
SELECT 'CREATE ROLE keycloak LOGIN' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'keycloak')\gexec
ALTER ROLE keycloak PASSWORD :'keycloak_password';
SELECT 'CREATE DATABASE keycloak OWNER keycloak' WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'keycloak')\gexec
REVOKE CONNECT, TEMPORARY ON DATABASE keycloak FROM PUBLIC;
\endif

\if :{?openfga_password}
SELECT 'CREATE ROLE openfga LOGIN' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'openfga')\gexec
ALTER ROLE openfga PASSWORD :'openfga_password';
SELECT 'CREATE DATABASE openfga OWNER openfga' WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'openfga')\gexec
REVOKE CONNECT, TEMPORARY ON DATABASE openfga FROM PUBLIC;
\endif

-- Keep those service roles out of the application database: by default anyone may connect to a database.
SELECT format('REVOKE CONNECT, TEMPORARY ON DATABASE %I FROM PUBLIC', current_database())\gexec
SELECT format('GRANT CONNECT, TEMPORARY ON DATABASE %I TO %I', current_database(), rolname)
  FROM pg_roles WHERE rolname IN ('platform_app', 'platform_migrator', 'platform_monitor')\gexec
