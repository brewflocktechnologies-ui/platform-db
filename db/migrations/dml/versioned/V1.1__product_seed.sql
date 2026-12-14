-- DML V1.1: platform.product reference data
-- Requires: the DDL stream
-- Source: PRODUCTOPS-9

INSERT INTO platform.product(code, name)
VALUES ('SUPPORT', 'Support Platform')
ON CONFLICT (code) DO NOTHING;
