-- DDL V30.1: platform.chat_agent (ddl)
-- Source: PRODUCTOPS-17

-- Tenant-wide: capacity is per agent across workspaces. No CHECK against max_concurrent on purpose:
-- capacity may be lowered below current occupancy; the application stops new allocations instead.
CREATE TABLE platform.chat_agent (
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  user_id uuid NOT NULL,
  workforce_status text NOT NULL DEFAULT 'OFFLINE' CHECK (workforce_status IN ('AVAILABLE', 'BUSY', 'AWAY', 'BREAK', 'OFFLINE')),
  max_concurrent integer NOT NULL DEFAULT 3 CHECK (max_concurrent >= 0),
  active_count integer NOT NULL DEFAULT 0 CHECK (active_count >= 0),
  reserved_count integer NOT NULL DEFAULT 0 CHECK (reserved_count >= 0),
  max_pending_offers integer NOT NULL DEFAULT 1 CHECK (max_pending_offers >= 0),
  last_assigned_at timestamptz,
  version bigint NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  created_by text,
  updated_by text,
  comments text,
  PRIMARY KEY (tenant_id, user_id),
  FOREIGN KEY (tenant_id, user_id) REFERENCES platform.tenant_membership(tenant_id, user_id)
);
