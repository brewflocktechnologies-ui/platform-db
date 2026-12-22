-- DDL V76.1: agent.model_invocation (whose key paid)
-- Source: platform-aiagent, a tenant's own provider key (docs/adr/0024 there)

-- True when the attempt was answered with the tenant's own provider key: the provider bills the tenant
-- for it, not the platform. Reports separate the two; rows from before the column are the platform's.
ALTER TABLE agent.model_invocation ADD COLUMN own_key boolean NOT NULL DEFAULT false;
