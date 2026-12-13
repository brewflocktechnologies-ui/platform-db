-- DDL V27.1: indexes that lead on the full column set of each foreign key
-- Stream: DDL
-- Requires: DDL V1.1 to V26.3 (all tables)
--
-- Without such an index, a delete or key update on the parent row scans the child table to check
-- the constraint, and joins from parent to child have no access path. Four of these foreign keys
-- already had a partial index (active assignment, active queue entry, queue claim); a partial index
-- does not cover every child row, so they get a full one too.
--
-- Local and CI databases are empty when this runs, so plain CREATE INDEX is fine here.
--
-- ON AN ENVIRONMENT WITH DATA, build these indexes first, outside this migration:
--   1. Check for invalid leftovers from an earlier failed build; drop them before anything else:
--        SELECT indexrelid::regclass FROM pg_index WHERE NOT indisvalid;
--   2. Create each index below with CREATE INDEX CONCURRENTLY, using the same name and columns.
--      Run each statement on its own, outside a transaction.
--   3. Then run the migration. IF NOT EXISTS skips indexes that already exist, so it does not
--      rebuild them under a write lock.
-- Flyway cannot run CONCURRENTLY itself: a non-transactional script hangs on CONCURRENTLY, because
-- Flyway's connection keeps a transaction open while the script runs.

-- Foundation tables
CREATE INDEX IF NOT EXISTS ix_organization_tenant ON platform.organization(tenant_id);
CREATE INDEX IF NOT EXISTS ix_workspace_tenant ON platform.workspace(tenant_id);
CREATE INDEX IF NOT EXISTS ix_workspace_organization ON platform.workspace(organization_id);
CREATE INDEX IF NOT EXISTS ix_subscription_tenant ON platform.subscription(tenant_id);

-- Chat tables
CREATE INDEX IF NOT EXISTS ix_chat_inbox_channel ON platform.chat_inbox(tenant_id, channel_id);
CREATE INDEX IF NOT EXISTS ix_chat_contact_identity_contact ON platform.chat_contact_identity(tenant_id, contact_id);
CREATE INDEX IF NOT EXISTS ix_chat_visitor_session_channel ON platform.chat_visitor_session(tenant_id, channel_id);
CREATE INDEX IF NOT EXISTS ix_chat_visitor_session_contact ON platform.chat_visitor_session(tenant_id, contact_id);
CREATE INDEX IF NOT EXISTS ix_chat_agent_skill_agent ON platform.chat_agent_skill(tenant_id, agent_id);
CREATE INDEX IF NOT EXISTS ix_chat_inbox_agent_agent ON platform.chat_inbox_agent(tenant_id, agent_id);
CREATE INDEX IF NOT EXISTS ix_chat_queue_inbox ON platform.chat_queue(tenant_id, inbox_id);
CREATE INDEX IF NOT EXISTS ix_chat_routing_policy_queue ON platform.chat_routing_policy(tenant_id, queue_id);
CREATE INDEX IF NOT EXISTS ix_chat_conversation_assigned_agent ON platform.chat_conversation(tenant_id, assigned_agent_id);
CREATE INDEX IF NOT EXISTS ix_chat_conversation_channel ON platform.chat_conversation(tenant_id, channel_id);
CREATE INDEX IF NOT EXISTS ix_chat_conversation_contact ON platform.chat_conversation(tenant_id, contact_id);
CREATE INDEX IF NOT EXISTS ix_chat_queue_entry_conversation ON platform.chat_queue_entry(tenant_id, conversation_id);
CREATE INDEX IF NOT EXISTS ix_chat_queue_entry_queue ON platform.chat_queue_entry(tenant_id, queue_id);
CREATE INDEX IF NOT EXISTS ix_chat_conversation_assignment_conversation ON platform.chat_conversation_assignment(tenant_id, conversation_id);
CREATE INDEX IF NOT EXISTS ix_chat_conversation_assignment_agent ON platform.chat_conversation_assignment(tenant_id, agent_id);
CREATE INDEX IF NOT EXISTS ix_chat_attachment_message ON platform.chat_attachment(tenant_id, message_id);
CREATE INDEX IF NOT EXISTS ix_chat_conversation_event_conversation ON platform.chat_conversation_event(tenant_id, conversation_id);
CREATE INDEX IF NOT EXISTS ix_chat_assignment_attempt_conversation ON platform.chat_assignment_attempt(tenant_id, conversation_id);
CREATE INDEX IF NOT EXISTS ix_chat_assignment_attempt_queue ON platform.chat_assignment_attempt(tenant_id, queue_id);
