-- DDL V28.2: platform.chat_contact (index)
-- Source: PRODUCTOPS-17

-- One contact per signed-in user and workspace; anonymous contacts have no user.
CREATE UNIQUE INDEX uq_chat_contact_user ON platform.chat_contact(tenant_id, workspace_id, platform_user_id)
  WHERE platform_user_id IS NOT NULL;
