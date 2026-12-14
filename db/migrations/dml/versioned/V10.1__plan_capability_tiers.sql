-- DML V10.1: what each plan includes (human chat is already in all three)
-- Requires: the DDL stream
-- Source: PRODUCTOPS-14

INSERT INTO platform.plan_capability(plan_id, capability_id, enabled)
SELECT p.id, c.id, true
FROM platform.plan p
JOIN platform.product pr ON pr.id = p.product_id AND pr.code = 'SUPPORT'
JOIN (VALUES ('PROFESSIONAL', 'AI_CHAT'), ('PROFESSIONAL', 'AI_HANDOFF'),
             ('ENTERPRISE', 'AI_CHAT'), ('ENTERPRISE', 'AI_HANDOFF'),
             ('ENTERPRISE', 'AUDIT_EXPORT'), ('ENTERPRISE', 'SAML')) AS t(plan_code, capability_code)
  ON t.plan_code = p.code
JOIN platform.capability c ON c.code = t.capability_code
ON CONFLICT DO NOTHING;
