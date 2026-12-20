-- DDL V58.1: agent_checkpoint (ddl)
-- Source: platform-aiagent, Phase 2 (docs/adr/0005 there)

-- The working state of a run while it executes: the tables of the library langgraph-checkpoint-postgres
-- 3.3.0, copied from its own migrations 1 to 9. The service never runs the library's setup(); upgrading the
-- library is a migration here. thread_id is the id of an agent.run, minted by the service.
-- These tables have no tenant_id column: the library writes them. Their tenant is that of the run, and
-- row-level security enforces it (V52.2).
CREATE SCHEMA IF NOT EXISTS agent_checkpoint;

CREATE TABLE agent_checkpoint.checkpoints (
  thread_id text NOT NULL,
  checkpoint_ns text NOT NULL DEFAULT '',
  checkpoint_id text NOT NULL,
  parent_checkpoint_id text,
  type text,
  checkpoint jsonb NOT NULL,
  metadata jsonb NOT NULL DEFAULT '{}',
  PRIMARY KEY (thread_id, checkpoint_ns, checkpoint_id)
);

CREATE TABLE agent_checkpoint.checkpoint_blobs (
  thread_id text NOT NULL,
  checkpoint_ns text NOT NULL DEFAULT '',
  channel text NOT NULL,
  version text NOT NULL,
  type text NOT NULL,
  blob bytea,
  PRIMARY KEY (thread_id, checkpoint_ns, channel, version)
);

CREATE TABLE agent_checkpoint.checkpoint_writes (
  thread_id text NOT NULL,
  checkpoint_ns text NOT NULL DEFAULT '',
  checkpoint_id text NOT NULL,
  task_id text NOT NULL,
  idx integer NOT NULL,
  channel text NOT NULL,
  type text,
  blob bytea NOT NULL,
  task_path text NOT NULL DEFAULT '',
  PRIMARY KEY (thread_id, checkpoint_ns, checkpoint_id, task_id, idx)
);
