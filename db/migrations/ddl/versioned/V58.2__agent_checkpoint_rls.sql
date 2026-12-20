-- DDL V58.2: agent_checkpoint (rls)
-- Source: platform-aiagent, Phase 2

-- A checkpoint row belongs to the tenant of its run. agent.run has forced row-level security itself, so the
-- lookup sees only runs of the tenant that is set; the tenant is compared here as well.
DO $$
DECLARE
  t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['checkpoints', 'checkpoint_blobs', 'checkpoint_writes'] LOOP
    EXECUTE format('ALTER TABLE agent_checkpoint.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('ALTER TABLE agent_checkpoint.%I FORCE ROW LEVEL SECURITY', t);
    EXECUTE format($p$
      CREATE POLICY tenant_scope ON agent_checkpoint.%I
        FOR ALL
        USING (EXISTS (SELECT 1 FROM agent.run r WHERE r.id = thread_id::uuid
                       AND r.tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid))
        WITH CHECK (EXISTS (SELECT 1 FROM agent.run r WHERE r.id = thread_id::uuid
                       AND r.tenant_id = NULLIF(current_setting('app.tenant_id', true), '')::uuid))
    $p$, t);
  END LOOP;
END
$$;
