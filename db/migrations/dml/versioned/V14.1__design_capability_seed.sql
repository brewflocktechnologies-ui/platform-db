-- DML V14.1: the design studio capability and the plans that include it
-- Requires: the DDL stream
-- Source: studio-postgres-port-plan.md, Phase 1

INSERT INTO platform.capability(code, description)
VALUES ('DESIGN_STUDIO', 'Design studio: tenant design systems and widget look-and-feel')
ON CONFLICT (code) DO NOTHING;

INSERT INTO platform.plan_capability(plan_id, capability_id, enabled)
SELECT p.id, c.id, true
FROM platform.plan p
JOIN platform.product pr ON pr.id = p.product_id AND pr.code = 'SUPPORT'
JOIN platform.capability c ON c.code = 'DESIGN_STUDIO'
WHERE p.code IN ('PROFESSIONAL', 'ENTERPRISE')
ON CONFLICT DO NOTHING;
