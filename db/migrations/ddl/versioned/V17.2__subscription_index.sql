-- DDL V17.2: platform.subscription (index)
-- Source: PRODUCTOPS-9

CREATE UNIQUE INDEX uq_subscription_current ON platform.subscription(tenant_id, product_id)
  WHERE status IN ('TRIAL', 'ACTIVE', 'PAST_DUE');
