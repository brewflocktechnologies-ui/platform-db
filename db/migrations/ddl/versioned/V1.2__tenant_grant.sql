-- DDL V1.2: platform.tenant (grant)
-- Source: PRODUCTOPS-9

DO $block$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'platform_app_rw') THEN
    CREATE ROLE platform_app_rw NOLOGIN NOBYPASSRLS;
  END IF;
END
$block$;

GRANT USAGE ON SCHEMA platform TO platform_app_rw;

GRANT SELECT ON platform.tenant TO platform_app_rw;
