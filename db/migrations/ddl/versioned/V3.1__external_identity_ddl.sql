-- DDL V3.1: platform.external_identity (ddl)
-- Source: PRODUCTOPS-9

CREATE TABLE platform.external_identity (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES platform.platform_user(id),
  issuer text NOT NULL,
  subject text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (issuer, subject),
  UNIQUE (user_id, issuer)
);
