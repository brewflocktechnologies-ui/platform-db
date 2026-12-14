-- DML V2.1: platform.plan reference data
-- Requires: the DDL stream
-- Source: PRODUCTOPS-9

INSERT INTO platform.plan(product_id, code, name)
SELECT id, v.code, v.name
FROM platform.product
CROSS JOIN (VALUES ('STARTER', 'Starter'), ('PROFESSIONAL', 'Professional'), ('ENTERPRISE', 'Enterprise')) AS v(code, name)
WHERE product.code = 'SUPPORT'
ON CONFLICT (product_id, code) DO NOTHING;
