-- DDL V40.1: platform.chat_pending_work (ddl)
-- Source: PRODUCTOPS-17

-- Which tenants have background work (adr-002). Readable across tenants while no tenant is set, so it
-- holds ids and times only: never add a column with tenant data, audit text included.
CREATE TABLE platform.chat_pending_work (
  tenant_id uuid NOT NULL REFERENCES platform.tenant(id),
  kind text NOT NULL CHECK (kind IN ('OUTBOX', 'DISPATCH', 'OFFER_EXPIRY', 'PRESENCE')),
  due_at timestamptz,
  PRIMARY KEY (tenant_id, kind)
);
