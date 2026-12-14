-- DDL V20.2: platform.tenant_outbox (index)
-- Source: PRODUCTOPS-9

CREATE INDEX ix_outbox_pending ON platform.tenant_outbox(created_at) WHERE published_at IS NULL;
