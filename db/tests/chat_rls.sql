-- Chat tables as the application role: tenant and workspace isolation, the chat_pending_work exception and
-- the constraints the application relies on. Run as the database admin AFTER the migrations and roles.sql:
--   psql -v ON_ERROR_STOP=1 -f db/tests/chat_rls.sql
-- Raises on the first failure and rolls everything back, so it leaves no rows.
\set ON_ERROR_STOP on
BEGIN;

-- Raises unless the statement fails with exactly this SQLSTATE
CREATE FUNCTION pg_temp.refused(state text, stmt text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        EXECUTE stmt;
        RAISE EXCEPTION USING ERRCODE = 'TEST0', MESSAGE = 'succeeded';
    EXCEPTION WHEN OTHERS THEN
        IF SQLSTATE = state THEN RETURN; END IF;
        RAISE EXCEPTION 'expected SQLSTATE %, got % (%): %', state, SQLSTATE, SQLERRM, stmt;
    END;
END
$$;

-- Fixture ids: <table prefix>-…-0fffffffff<owner>, owner a1, a2 (tenant A's two workspaces) or b1 (tenant B)
CREATE FUNCTION pg_temp.id(prefix text, owner text) RETURNS uuid LANGUAGE sql AS
    $$ SELECT (prefix || '-0000-4000-8000-ffffffffff' || owner)::uuid $$;

-- Every chat table gets a row for tenant A (workspace a1) and tenant B
DO $$
DECLARE
    w record;
    t uuid; ws uuid; u uuid;
BEGIN
    INSERT INTO platform.tenant (id, tenant_key, name) VALUES
        (pg_temp.id('00000000', 'a0'), 'chat-test-a', 'A'), (pg_temp.id('00000000', 'b0'), 'chat-test-b', 'B');
    FOR w IN SELECT * FROM (VALUES ('a0', 'a1'), ('a0', 'a2'), ('b0', 'b1')) v(tenant, o) LOOP
        t := pg_temp.id('00000000', w.tenant);
        ws := pg_temp.id('30000000', w.o);
        u := pg_temp.id('10000000', w.o);
        INSERT INTO platform.organization (id, tenant_id, name) VALUES (pg_temp.id('20000000', w.o), t, w.o);
        INSERT INTO platform.workspace (id, tenant_id, organization_id, name) VALUES (ws, t, pg_temp.id('20000000', w.o), w.o);
        INSERT INTO platform.platform_user (id) VALUES (u);
        INSERT INTO platform.tenant_membership (tenant_id, user_id, role_code) VALUES (t, u, 'TENANT_OWNER');
        INSERT INTO platform.workspace_membership (tenant_id, workspace_id, user_id, role_code) VALUES (t, ws, u, 'WORKSPACE_MEMBER');
        INSERT INTO platform.chat_inbox (id, tenant_id, workspace_id, code, name) VALUES (pg_temp.id('40000000', w.o), t, ws, 'main', 'Main');
        INSERT INTO platform.chat_contact (id, tenant_id, workspace_id) VALUES (pg_temp.id('50000000', w.o), t, ws);
        INSERT INTO platform.chat_conversation (id, tenant_id, workspace_id, inbox_id, contact_id)
            VALUES (pg_temp.id('60000000', w.o), t, ws, pg_temp.id('40000000', w.o), pg_temp.id('50000000', w.o));
        -- workspace a2 stops here: it only supplies parents to point at from a1
        CONTINUE WHEN w.o = 'a2';
        INSERT INTO platform.chat_widget_site (id, tenant_id, workspace_id, inbox_id, name, public_key)
            VALUES (pg_temp.id('70000000', w.o), t, ws, pg_temp.id('40000000', w.o), 'site', t || '.' || w.o);
        INSERT INTO platform.chat_widget_config (tenant_id, workspace_id, widget_site_id, settings)
            VALUES (t, ws, pg_temp.id('70000000', w.o), jsonb_build_object('data-brand', w.o));
        INSERT INTO platform.chat_visitor_session (tenant_id, workspace_id, widget_site_id, contact_id, token_hash, expires_at)
            VALUES (t, ws, pg_temp.id('70000000', w.o), pg_temp.id('50000000', w.o), '\x01', now() + interval '1 hour');
        INSERT INTO platform.chat_agent (tenant_id, user_id) VALUES (t, u);
        INSERT INTO platform.chat_agent_session (tenant_id, user_id, client_session_id, lease_expires_at)
            VALUES (t, u, gen_random_uuid(), now());
        INSERT INTO platform.chat_agent_inbox (tenant_id, workspace_id, inbox_id, user_id)
            VALUES (t, ws, pg_temp.id('40000000', w.o), u);
        INSERT INTO platform.chat_participant (id, tenant_id, workspace_id, conversation_id, participant_type, contact_id)
            VALUES (pg_temp.id('80000000', w.o), t, ws, pg_temp.id('60000000', w.o), 'CUSTOMER', pg_temp.id('50000000', w.o));
        INSERT INTO platform.chat_message (tenant_id, workspace_id, conversation_id, participant_id, conversation_seq, client_message_id, request_hash, body)
            VALUES (t, ws, pg_temp.id('60000000', w.o), pg_temp.id('80000000', w.o), 1, pg_temp.id('90000000', w.o), '\x01', 'hello');
        INSERT INTO platform.chat_read_cursor (tenant_id, workspace_id, conversation_id, participant_id)
            VALUES (t, ws, pg_temp.id('60000000', w.o), pg_temp.id('80000000', w.o));
        INSERT INTO platform.chat_queue_entry (id, tenant_id, workspace_id, inbox_id, conversation_id)
            VALUES (pg_temp.id('a0000000', w.o), t, ws, pg_temp.id('40000000', w.o), pg_temp.id('60000000', w.o));
        INSERT INTO platform.chat_assignment (tenant_id, workspace_id, conversation_id, queue_entry_id, agent_user_id, status, source, offer_expires_at)
            VALUES (t, ws, pg_temp.id('60000000', w.o), pg_temp.id('a0000000', w.o), u, 'OFFERED', 'AUTO', now() + interval '1 minute');
        INSERT INTO platform.chat_outbox (tenant_id, event_id, aggregate_type, aggregate_id, aggregate_version, event_type, payload)
            VALUES (t, gen_random_uuid(), 'conversation', pg_temp.id('60000000', w.o), 1, 'conversation.created', '{}');
        INSERT INTO platform.chat_pending_work (tenant_id, kind, due_at) VALUES (t, 'OUTBOX', now());
    END LOOP;
END
$$;

-- The list the checks below loop over, and proof that each table really has a row of each tenant
CREATE TEMP TABLE chat_table AS
    SELECT relname::text AS name FROM pg_class
    WHERE relnamespace = 'platform'::regnamespace AND relkind = 'r' AND relname LIKE 'chat\_%';
GRANT SELECT ON chat_table TO platform_app;

DO $$
DECLARE
    t text; n bigint;
BEGIN
    IF (SELECT count(*) FROM chat_table) <> 16 THEN
        RAISE EXCEPTION 'expected 16 chat tables; add the new one to the fixtures';
    END IF;
    FOR t IN SELECT name FROM chat_table LOOP
        EXECUTE format('SELECT count(DISTINCT tenant_id) FROM platform.%I', t) INTO n;
        IF n < 2 THEN RAISE EXCEPTION 'no fixture row per tenant in %', t; END IF;
        -- asked one at a time: a list of privileges is true when any one of them is held
        IF NOT (has_table_privilege('platform_app', 'platform.' || t, 'INSERT')
                AND has_table_privilege('platform_app', 'platform.' || t, 'UPDATE')) THEN
            RAISE EXCEPTION 'platform_app cannot insert into or update %', t;
        END IF;
    END LOOP;
END
$$;

SET LOCAL ROLE platform_app;

-- No tenant: only chat_pending_work is readable, nothing is writable
DO $$
DECLARE
    a constant uuid := pg_temp.id('00000000', 'a0');
    b constant uuid := pg_temp.id('00000000', 'b0');
    t text; n bigint;
BEGIN
    IF (SELECT count(*) FROM platform.chat_pending_work WHERE tenant_id IN (a, b)) <> 2 THEN
        RAISE EXCEPTION 'a worker without a tenant does not see the pending work of both tenants';
    END IF;
    FOR t IN SELECT name FROM chat_table LOOP
        IF t <> 'chat_pending_work' THEN
            EXECUTE format('SELECT count(*) FROM platform.%I', t) INTO n;
            IF n <> 0 THEN RAISE EXCEPTION 'rows of % visible without a tenant', t; END IF;
        END IF;
        PERFORM pg_temp.refused('42501', format('INSERT INTO platform.%I (tenant_id) VALUES (%L)', t, a));
        EXECUTE format('UPDATE platform.%I SET tenant_id = tenant_id', t);
        GET DIAGNOSTICS n = ROW_COUNT;
        IF n <> 0 THEN RAISE EXCEPTION '% written without a tenant', t; END IF;
    END LOOP;
END
$$;

-- Tenant A: sees only its own rows, cannot write or reference tenant B, cannot delete
DO $$
DECLARE
    a constant uuid := pg_temp.id('00000000', 'a0');
    b constant uuid := pg_temp.id('00000000', 'b0');
    t text; n bigint;
BEGIN
    PERFORM set_config('app.tenant_id', a::text, true);
    FOR t IN SELECT name FROM chat_table LOOP
        EXECUTE format('SELECT count(*) FROM platform.%I WHERE tenant_id <> %L', t, a) INTO n;
        IF n <> 0 THEN RAISE EXCEPTION 'tenant A sees another tenant''s rows in %', t; END IF;
        EXECUTE format('SELECT count(*) FROM platform.%I', t) INTO n;
        IF n = 0 THEN RAISE EXCEPTION 'tenant A does not see its own rows in %', t; END IF;
        PERFORM pg_temp.refused('42501', format('INSERT INTO platform.%I (tenant_id) VALUES (%L)', t, b));
        PERFORM pg_temp.refused('42501', format('UPDATE platform.%I SET tenant_id = %L', t, b));
        PERFORM pg_temp.refused('42501', format('DELETE FROM platform.%I', t));
        PERFORM pg_temp.refused('42501', format('TRUNCATE platform.%I', t));
    END LOOP;

    -- Own tenant_id, parent of tenant B
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_conversation (tenant_id, workspace_id, inbox_id, contact_id) VALUES (%L, %L, %L, %L)',
        a, pg_temp.id('30000000', 'a1'), pg_temp.id('40000000', 'b1'), pg_temp.id('50000000', 'a1')));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_inbox (tenant_id, workspace_id, code, name) VALUES (%L, %L, ''x'', ''x'')',
        a, pg_temp.id('30000000', 'b1')));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_agent (tenant_id, user_id) VALUES (%L, %L)', a, pg_temp.id('10000000', 'b1')));

    -- the widget configuration of tenant B's site: not readable, not writable, and its site is not a parent for A
    IF EXISTS (SELECT 1 FROM platform.chat_widget_config WHERE widget_site_id = pg_temp.id('70000000', 'b1')) THEN
        RAISE EXCEPTION 'tenant A reads tenant B''s widget configuration';
    END IF;
    UPDATE platform.chat_widget_config SET settings = '{}' WHERE widget_site_id = pg_temp.id('70000000', 'b1');
    IF FOUND THEN RAISE EXCEPTION 'tenant A changed tenant B''s widget configuration'; END IF;
    PERFORM pg_temp.refused('42501', format(
        'INSERT INTO platform.chat_widget_config (tenant_id, workspace_id, widget_site_id) VALUES (%L, %L, %L)',
        b, pg_temp.id('30000000', 'b1'), pg_temp.id('70000000', 'b1')));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_widget_config (tenant_id, workspace_id, widget_site_id) VALUES (%L, %L, %L)',
        a, pg_temp.id('30000000', 'a1'), pg_temp.id('70000000', 'b1')));
END
$$;

-- A child cannot reference a parent in another workspace (a1 child, a2 parent), nor in another conversation
DO $$
DECLARE
    a constant uuid := pg_temp.id('00000000', 'a0');
    ws constant uuid := pg_temp.id('30000000', 'a1');
    ws2 constant uuid := pg_temp.id('30000000', 'a2');
    inbox constant uuid := pg_temp.id('40000000', 'a1');
    inbox2 constant uuid := pg_temp.id('40000000', 'a2');
    contact constant uuid := pg_temp.id('50000000', 'a1');
    contact2 constant uuid := pg_temp.id('50000000', 'a2');
    conv2 constant uuid := pg_temp.id('60000000', 'a2');
    part constant uuid := pg_temp.id('80000000', 'a1');
    agent constant uuid := pg_temp.id('10000000', 'a1');
    other_conv uuid := gen_random_uuid();
    other_contact uuid := gen_random_uuid();
    outsider constant uuid := pg_temp.id('10000000', 'a2');
BEGIN
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_widget_site (tenant_id, workspace_id, inbox_id, name, public_key) VALUES (%L, %L, %L, ''x'', %L)', a, ws, inbox2, a || '.x'));
    -- a public key carries its own tenant's prefix
    PERFORM pg_temp.refused('23514', format(
        'INSERT INTO platform.chat_widget_site (tenant_id, workspace_id, inbox_id, name, public_key) VALUES (%L, %L, %L, ''x'', %L)',
        a, ws, inbox, pg_temp.id('00000000', 'b0') || '.x'));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_visitor_session (tenant_id, workspace_id, widget_site_id, contact_id, token_hash, expires_at) VALUES (%L, %L, %L, %L, %L, now())',
        a, ws, pg_temp.id('70000000', 'a1'), contact2, '\x02'));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_agent_inbox (tenant_id, workspace_id, inbox_id, user_id) VALUES (%L, %L, %L, %L)', a, ws, inbox2, agent));
    -- the agent is not a member of workspace a2
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_agent_inbox (tenant_id, workspace_id, inbox_id, user_id) VALUES (%L, %L, %L, %L)', a, ws2, inbox2, agent));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_conversation (tenant_id, workspace_id, inbox_id, contact_id) VALUES (%L, %L, %L, %L)', a, ws, inbox2, contact));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_conversation (tenant_id, workspace_id, inbox_id, contact_id) VALUES (%L, %L, %L, %L)', a, ws, inbox, contact2));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_participant (tenant_id, workspace_id, conversation_id, participant_type) VALUES (%L, %L, %L, ''SYSTEM'')', a, ws, conv2));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_message (tenant_id, workspace_id, conversation_id, participant_id, conversation_seq, body) VALUES (%L, %L, %L, %L, 2, ''x'')', a, ws2, conv2, part));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_queue_entry (tenant_id, workspace_id, inbox_id, conversation_id, status) VALUES (%L, %L, %L, %L, ''CANCELLED'')', a, ws, inbox, conv2));

    -- Same workspace, another conversation: the first one's participant and queue entry do not carry over
    INSERT INTO platform.chat_conversation (id, tenant_id, workspace_id, inbox_id, contact_id) VALUES (other_conv, a, ws, inbox, contact);
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_message (tenant_id, workspace_id, conversation_id, participant_id, conversation_seq, body) VALUES (%L, %L, %L, %L, 1, ''x'')', a, ws, other_conv, part));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_read_cursor (tenant_id, workspace_id, conversation_id, participant_id) VALUES (%L, %L, %L, %L)', a, ws, other_conv, part));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_assignment (tenant_id, workspace_id, conversation_id, queue_entry_id, agent_user_id, status, source) VALUES (%L, %L, %L, %L, %L, ''RELEASED'', ''AUTO'')',
        a, ws, other_conv, pg_temp.id('a0000000', 'a1'), agent));

    -- a customer participant is the conversation's contact, not another contact of the workspace
    INSERT INTO platform.chat_contact (id, tenant_id, workspace_id) VALUES (other_contact, a, ws);
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_participant (tenant_id, workspace_id, conversation_id, participant_type, contact_id) VALUES (%L, %L, %L, ''CUSTOMER'', %L)',
        a, ws, other_conv, other_contact));

    -- an agent of the tenant who is not a member of workspace a1 cannot take part or be assigned there
    INSERT INTO platform.chat_agent (tenant_id, user_id) VALUES (a, outsider);
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_participant (tenant_id, workspace_id, conversation_id, participant_type, user_id) VALUES (%L, %L, %L, ''AGENT'', %L)',
        a, ws, other_conv, outsider));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.chat_assignment (tenant_id, workspace_id, conversation_id, queue_entry_id, agent_user_id, status, source) VALUES (%L, %L, %L, %L, %L, ''RELEASED'', ''AUTO'')',
        a, ws, pg_temp.id('60000000', 'a1'), pg_temp.id('a0000000', 'a1'), outsider));
END
$$;

-- Constraints the application relies on
DO $$
DECLARE
    a constant uuid := pg_temp.id('00000000', 'a0');
    ws constant uuid := pg_temp.id('30000000', 'a1');
    conv constant uuid := pg_temp.id('60000000', 'a1');
    part constant uuid := pg_temp.id('80000000', 'a1');
    queue_insert text; assignment_insert text; message_insert text; agent_join text; contact_insert text;
BEGIN
    queue_insert := format('INSERT INTO platform.chat_queue_entry (tenant_id, workspace_id, inbox_id, conversation_id) VALUES (%L, %L, %L, %L)',
                           a, ws, pg_temp.id('40000000', 'a1'), conv);
    assignment_insert := format('INSERT INTO platform.chat_assignment (tenant_id, workspace_id, conversation_id, queue_entry_id, agent_user_id, status, source) VALUES (%L, %L, %L, %L, %L, ''ACTIVE'', ''MANUAL_PICK'')',
                                a, ws, conv, pg_temp.id('a0000000', 'a1'), pg_temp.id('10000000', 'a1'));
    -- one current queue entry and assignment per conversation; a finished one makes room
    PERFORM pg_temp.refused('23505', queue_insert);
    PERFORM pg_temp.refused('23505', assignment_insert);
    UPDATE platform.chat_assignment SET status = 'DECLINED';
    EXECUTE assignment_insert;
    UPDATE platform.chat_queue_entry SET status = 'OFFERED';
    IF NOT FOUND THEN RAISE EXCEPTION 'no queue entry was offered'; END IF;
    PERFORM pg_temp.refused('23505', queue_insert);
    UPDATE platform.chat_queue_entry SET status = 'CONSUMED';
    EXECUTE queue_insert;

    -- arguments: seq, client_message_id, request_hash, body
    message_insert := format('INSERT INTO platform.chat_message (tenant_id, workspace_id, conversation_id, participant_id, conversation_seq, client_message_id, request_hash, body) VALUES (%L, %L, %L, %L, %%s, %%L, %%L, %%L)',
                             a, ws, conv, part);
    PERFORM pg_temp.refused('23505', format(message_insert, 1, NULL, NULL, 'x'));
    PERFORM pg_temp.refused('23505', format(message_insert, 2, pg_temp.id('90000000', 'a1'), '\x01', 'x'));
    PERFORM pg_temp.refused('23514', format(message_insert, 0, NULL, NULL, 'x'));
    PERFORM pg_temp.refused('23514', format(message_insert, 2, gen_random_uuid(), NULL, 'x'));
    PERFORM pg_temp.refused('23514', format(message_insert, 2, NULL, '\x01', 'x'));
    -- the limit is bytes, not characters
    PERFORM pg_temp.refused('23514', format(message_insert, 2, NULL, NULL, repeat(U&'\00E9', 4097)));
    EXECUTE format(message_insert, 2, NULL, NULL, repeat('x', 8192));

    PERFORM pg_temp.refused('23514', 'UPDATE platform.chat_conversation SET lifecycle = ''CLOSED'', handling_state = ''QUEUED''');
    PERFORM pg_temp.refused('23514', format(
        'INSERT INTO platform.chat_participant (tenant_id, workspace_id, conversation_id, participant_type) VALUES (%L, %L, %L, ''AGENT'')', a, ws, conv));

    -- an offer expires; a claimed event has a lease
    PERFORM pg_temp.refused('23514', 'UPDATE platform.chat_assignment SET status = ''OFFERED'', offer_expires_at = NULL');
    PERFORM pg_temp.refused('23514', 'UPDATE platform.chat_outbox SET status = ''PROCESSING''');
    UPDATE platform.chat_outbox SET status = 'PROCESSING', locked_until = now() + interval '1 minute';

    -- a person is in a conversation once
    PERFORM pg_temp.refused('23505', format(
        'INSERT INTO platform.chat_participant (tenant_id, workspace_id, conversation_id, participant_type, contact_id) VALUES (%L, %L, %L, ''CUSTOMER'', %L)',
        a, ws, conv, pg_temp.id('50000000', 'a1')));
    agent_join := format('INSERT INTO platform.chat_participant (tenant_id, workspace_id, conversation_id, participant_type, user_id) VALUES (%L, %L, %L, ''AGENT'', %L)',
                         a, ws, conv, pg_temp.id('10000000', 'a1'));
    EXECUTE agent_join;
    PERFORM pg_temp.refused('23505', agent_join);

    -- one contact per signed-in user and workspace
    contact_insert := format('INSERT INTO platform.chat_contact (tenant_id, workspace_id, platform_user_id) VALUES (%L, %L, %L)',
                             a, ws, pg_temp.id('10000000', 'a1'));
    EXECUTE contact_insert;
    PERFORM pg_temp.refused('23505', contact_insert);

    -- a session token hash is used once per tenant
    PERFORM pg_temp.refused('23505', format(
        'INSERT INTO platform.chat_visitor_session (tenant_id, workspace_id, widget_site_id, contact_id, token_hash, expires_at) VALUES (%L, %L, %L, %L, %L, now())',
        a, ws, pg_temp.id('70000000', 'a1'), pg_temp.id('50000000', 'a1'), '\x01'));

    -- one widget configuration per site; settings is a JSON object of at most 32 KiB
    PERFORM pg_temp.refused('23505', format(
        'INSERT INTO platform.chat_widget_config (tenant_id, workspace_id, widget_site_id) VALUES (%L, %L, %L)',
        a, ws, pg_temp.id('70000000', 'a1')));
    PERFORM pg_temp.refused('23514', 'UPDATE platform.chat_widget_config SET settings = ''[]''');
    PERFORM pg_temp.refused('23514', 'UPDATE platform.chat_widget_config SET settings = ''"x"''');
    PERFORM pg_temp.refused('23514', format(
        'UPDATE platform.chat_widget_config SET settings = jsonb_build_object(''data-x'', %L)', repeat('x', 32768)));
    UPDATE platform.chat_widget_config SET settings = jsonb_build_object('data-x', repeat('x', 32000)), updated_at = now();
    IF NOT FOUND THEN RAISE EXCEPTION 'the widget configuration was not updated'; END IF;

    -- capacity may drop below what the agent already holds; counters never go negative
    UPDATE platform.chat_agent SET active_count = 2, reserved_count = 1;
    UPDATE platform.chat_agent SET max_concurrent = 1;
    IF NOT FOUND THEN RAISE EXCEPTION 'capacity was not lowered'; END IF;
    PERFORM pg_temp.refused('23514', 'UPDATE platform.chat_agent SET active_count = -1');
    PERFORM pg_temp.refused('23514', 'UPDATE platform.chat_agent SET reserved_count = -1');
END
$$;

ROLLBACK;
\echo chat isolation and constraint checks passed
