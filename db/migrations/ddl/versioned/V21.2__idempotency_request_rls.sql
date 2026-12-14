-- DDL V21.2: platform.idempotency_request (rls)
-- Source: PRODUCTOPS-11

ALTER TABLE platform.idempotency_request ENABLE ROW LEVEL SECURITY;
ALTER TABLE platform.idempotency_request FORCE ROW LEVEL SECURITY;
CREATE POLICY own_requests ON platform.idempotency_request
  FOR ALL
  USING (user_id = NULLIF(current_setting('app.user_id', true), '')::uuid)
  WITH CHECK (user_id = NULLIF(current_setting('app.user_id', true), '')::uuid);
