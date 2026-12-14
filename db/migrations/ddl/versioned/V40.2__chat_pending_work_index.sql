-- DDL V40.2: platform.chat_pending_work (index)
-- Source: PRODUCTOPS-17

CREATE INDEX ix_chat_pending_work_due ON platform.chat_pending_work(kind, due_at);
