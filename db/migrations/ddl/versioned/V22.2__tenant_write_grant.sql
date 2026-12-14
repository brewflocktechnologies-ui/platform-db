-- DDL V22.2: platform.tenant (grant)
-- Source: PRODUCTOPS-11

-- Safe with the policy of V22.1: a row can only be written when its id is the transaction's tenant.
GRANT INSERT, UPDATE ON platform.tenant TO platform_app_rw;
