-- DDL V33.1: platform.chat_conversation (ddl)
-- Source: PRODUCTOPS-17

CREATE TABLE platform.chat_conversation (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  workspace_id uuid NOT NULL,
  inbox_id uuid NOT NULL,
  contact_id uuid NOT NULL,
  lifecycle text NOT NULL DEFAULT 'OPEN' CHECK (lifecycle IN ('OPEN', 'CLOSED')),
  handling_state text NOT NULL DEFAULT 'UNASSIGNED' CHECK (handling_state IN ('UNASSIGNED', 'QUEUED', 'OFFERED', 'HUMAN_ACTIVE')),
  subject text,
  last_message_seq bigint NOT NULL DEFAULT 0 CHECK (last_message_seq >= 0),
  last_message_at timestamptz NOT NULL DEFAULT now(),
  closed_at timestamptz,
  close_reason text,
  version bigint NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  UNIQUE (tenant_id, workspace_id, id),
  -- lets a customer participant require the conversation's own contact
  UNIQUE (tenant_id, workspace_id, id, contact_id),
  CHECK (lifecycle <> 'CLOSED' OR handling_state = 'UNASSIGNED'),
  FOREIGN KEY (tenant_id, workspace_id) REFERENCES platform.workspace(tenant_id, id),
  FOREIGN KEY (tenant_id, workspace_id, inbox_id) REFERENCES platform.chat_inbox(tenant_id, workspace_id, id),
  FOREIGN KEY (tenant_id, workspace_id, contact_id) REFERENCES platform.chat_contact(tenant_id, workspace_id, id)
);
