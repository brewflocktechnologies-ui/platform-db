-- DDL V75.1: agent.knowledge_source (the knowledge base a dataset is in)
-- Source: platform-aiagent, a second knowledge provider (docs/adr/0025 there)

-- A dataset id means something to one knowledge base only. A search asks the provider the service is
-- configured with for the datasets recorded for that provider, so a dataset of one is never sent to another.
ALTER TABLE agent.knowledge_source ADD COLUMN provider text NOT NULL DEFAULT 'ragflow'
  CHECK (provider IN ('ragflow', 'r2r'));
-- One dataset per audience in each knowledge base, where it was one per audience
ALTER TABLE agent.knowledge_source DROP CONSTRAINT knowledge_source_tenant_id_audience_key;
ALTER TABLE agent.knowledge_source
  ADD CONSTRAINT knowledge_source_tenant_provider_audience_key UNIQUE (tenant_id, provider, audience);
