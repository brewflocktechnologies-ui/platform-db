-- DDL V63.1: agent.conversation (summary position)
-- Source: platform-aiagent, Phase 2 (docs/adr/0015 there)

-- conversation.summary stands for the messages up to and including this message.seq; newer messages are
-- read as they are. 0: nothing is summarised yet.
ALTER TABLE agent.conversation ADD COLUMN summary_seq bigint NOT NULL DEFAULT 0;
