-- DML V3.1: platform.capability reference data
-- Requires: the DDL stream
-- Source: PRODUCTOPS-9

INSERT INTO platform.capability(code, description)
VALUES
  ('HUMAN_CHAT', 'Human-to-human support'),
  ('AI_CHAT', 'AI-only support'),
  ('AI_HANDOFF', 'AI-first human handoff'),
  ('AUDIT_EXPORT', 'Audit export'),
  ('SAML', 'Enterprise SAML')
ON CONFLICT (code) DO NOTHING;
