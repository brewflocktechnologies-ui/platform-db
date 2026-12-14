-- DDL V41.1: platform.chat_visitor_session (index, added after V40)
-- Plane: PRODUCTOPS-17
-- The anonymous open limit looks up a contact's sessions, then their widget site.

CREATE INDEX ix_chat_visitor_session_contact ON platform.chat_visitor_session(tenant_id, contact_id, widget_site_id);
