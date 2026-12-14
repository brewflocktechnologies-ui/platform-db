-- DML V7.1: platform.plan_capability reference data
-- Requires: the DDL stream
-- Source: PRODUCTOPS-9

INSERT INTO platform.plan_capability(plan_id, capability_id, enabled)
SELECT p.id, c.id, true
FROM platform.plan p
JOIN platform.product pr ON pr.id = p.product_id
JOIN platform.capability c ON c.code = 'HUMAN_CHAT'
WHERE pr.code = 'SUPPORT'
ON CONFLICT DO NOTHING;
