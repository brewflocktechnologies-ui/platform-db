-- DDL V7.1: platform.plan_capability (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.plan_capability (
  plan_id uuid NOT NULL REFERENCES platform.plan(id),
  capability_id uuid NOT NULL REFERENCES platform.capability(id),
  enabled boolean NOT NULL DEFAULT true,
  limit_value bigint CHECK (limit_value >= 0),
  created_by text,
  updated_by text,
  comments text,
  PRIMARY KEY (plan_id, capability_id)
);
