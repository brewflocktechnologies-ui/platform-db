-- DDL V52.1: agent.enter_tenant (function)
-- Source: platform-aiagent, Phase 1 (docs/adr/0014 there)

-- How the agent service enters a tenant for a signed-in person. The service has no right on any platform
-- table; this is its only view of identities, memberships and permissions.
-- It answers one row (the platform user and the permissions of their tenant role) when the token's issuer
-- and subject belong to an active user with an active membership of an active tenant, and leaves
-- app.tenant_id set for the rest of the transaction. Otherwise it answers no row and clears the setting.
-- SECURITY DEFINER: it reads tables with forced row-level security as their owner, inside the tenant it
-- has just set, so it sees that tenant's rows only.
CREATE FUNCTION agent.enter_tenant(p_issuer text, p_subject text, p_tenant uuid)
RETURNS TABLE (user_id uuid, permissions text[])
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog
AS $$
BEGIN
  PERFORM set_config('app.tenant_id', p_tenant::text, true);
  RETURN QUERY
    SELECT u.id,
           COALESCE((SELECT array_agg(rp.permission_code ORDER BY rp.permission_code)
                     FROM platform.role_permission rp WHERE rp.role_code = m.role_code), '{}')
    FROM platform.external_identity e
    JOIN platform.platform_user u ON u.id = e.user_id AND u.status = 'ACTIVE'
    JOIN platform.tenant_membership m ON m.user_id = u.id AND m.tenant_id = p_tenant AND m.status = 'ACTIVE'
    JOIN platform.tenant t ON t.id = m.tenant_id AND t.status = 'ACTIVE'
    WHERE e.issuer = p_issuer AND e.subject = p_subject;
  IF NOT FOUND THEN
    PERFORM set_config('app.tenant_id', '', true);
  END IF;
END
$$;

REVOKE ALL ON FUNCTION agent.enter_tenant(text, text, uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION agent.enter_tenant(text, text, uuid) TO agent_app_rw;
