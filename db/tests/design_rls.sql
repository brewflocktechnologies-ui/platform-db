-- Design-system tables as the application role: tenant isolation, immutable versions, the public directory
-- exception and the constraints the application relies on. Run as the database admin AFTER the migrations and roles.sql:
--   psql -v ON_ERROR_STOP=1 -f db/tests/design_rls.sql
-- Raises on the first failure and rolls everything back, so it leaves no rows.
\set ON_ERROR_STOP on
BEGIN;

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

-- Fixture ids: <prefix>-0000-4000-8000-ffffffffff<owner>, owner a0 (tenant A) or b0 (tenant B)
CREATE FUNCTION pg_temp.id(prefix text, owner text) RETURNS uuid LANGUAGE sql AS
    $$ SELECT (prefix || '-0000-4000-8000-ffffffffff' || owner)::uuid $$;

-- Each tenant: a default system (published, version 1.0.0 current), a draft-only variant, a font, a directory row
-- for each system (the variant unpublished) and a setting row.
DO $$
DECLARE
    w text; t uuid; k text; ds uuid;
BEGIN
    FOREACH w IN ARRAY ARRAY['a0', 'b0'] LOOP
        t := pg_temp.id('00000000', w);
        k := 'design-test-' || left(w, 1);
        ds := pg_temp.id('d0000000', w);
        INSERT INTO platform.tenant (id, tenant_key, name) VALUES (t, k, w);
        INSERT INTO platform.design_system (id, tenant_id, system_id, is_default, label, draft_input, draft_updated_at)
            VALUES (ds, t, k, true, w, '{"a":1}', now());
        INSERT INTO platform.design_system_version (tenant_id, design_system_id, version, canonical_version, reason, label, input, tokens_css, tokens_json, manifest_json)
            VALUES (t, ds, '1.0.0', '1.0.0', 'PUBLISH', w, '{"a":1}', ':root{}', '{}', '{"v":1}');
        UPDATE platform.design_system SET current_version = '1.0.0' WHERE id = ds;
        INSERT INTO platform.design_system (id, tenant_id, system_id, is_default, label)
            VALUES (pg_temp.id('d1000000', w), t, k || '--dark', false, 'Dark');
        INSERT INTO platform.design_system_font (tenant_id, sha256, size_bytes, data, published_at)
            VALUES (t, repeat('a', 64), 3, '\x010203', now());
        INSERT INTO platform.design_system_directory (system_id, tenant_id, tenant_key, published) VALUES (k, t, k, true);
        INSERT INTO platform.design_system_directory (system_id, tenant_id, tenant_key, published) VALUES (k || '--dark', t, k, false);
        INSERT INTO platform.design_tenant_setting (tenant_id, widget_saved) VALUES (t, true);
    END LOOP;
END
$$;

CREATE TEMP TABLE design_table AS
    SELECT relname::text AS name FROM pg_class
    WHERE relnamespace = 'platform'::regnamespace AND relkind = 'r' AND relname LIKE 'design\_%';
GRANT SELECT ON design_table TO platform_app;

DO $$
DECLARE t text; n bigint;
BEGIN
    IF (SELECT count(*) FROM design_table) <> 5 THEN
        RAISE EXCEPTION 'expected 5 design tables; add the new one to the fixtures';
    END IF;
    FOR t IN SELECT name FROM design_table LOOP
        EXECUTE format('SELECT count(DISTINCT tenant_id) FROM platform.%I', t) INTO n;
        IF n < 2 THEN RAISE EXCEPTION 'no fixture row per tenant in %', t; END IF;
    END LOOP;
END
$$;

SET LOCAL ROLE platform_app;

-- No tenant: only the published directory rows are readable; nothing is writable
DO $$
DECLARE t text; n bigint;
BEGIN
    IF (SELECT count(*) FROM platform.design_system_directory) <> 2 THEN
        RAISE EXCEPTION 'a public request must see exactly the published directory rows';
    END IF;
    IF EXISTS (SELECT 1 FROM platform.design_system_directory WHERE NOT published) THEN
        RAISE EXCEPTION 'an unpublished system is visible without a tenant';
    END IF;
    FOR t IN SELECT name FROM design_table LOOP
        IF t <> 'design_system_directory' THEN
            EXECUTE format('SELECT count(*) FROM platform.%I', t) INTO n;
            IF n <> 0 THEN RAISE EXCEPTION 'rows of % visible without a tenant', t; END IF;
        END IF;
        PERFORM pg_temp.refused('42501', format('INSERT INTO platform.%I (tenant_id) VALUES (%L)', t, pg_temp.id('00000000', 'a0')));
        IF t = 'design_system_version' THEN
            PERFORM pg_temp.refused('42501', 'UPDATE platform.design_system_version SET tenant_id = tenant_id');
        ELSE
            EXECUTE format('UPDATE platform.%I SET tenant_id = tenant_id', t);
            GET DIAGNOSTICS n = ROW_COUNT;
            IF n <> 0 THEN RAISE EXCEPTION '% written without a tenant', t; END IF;
        END IF;
    END LOOP;
END
$$;

-- Tenant A: its own rows only; cannot write B's; versions cannot be updated
DO $$
DECLARE
    a constant uuid := pg_temp.id('00000000', 'a0');
    b constant uuid := pg_temp.id('00000000', 'b0');
    t text; n bigint;
BEGIN
    PERFORM set_config('app.tenant_id', a::text, true);
    FOR t IN SELECT name FROM design_table LOOP
        EXECUTE format('SELECT count(*) FROM platform.%I WHERE tenant_id <> %L', t, a) INTO n;
        IF n <> 0 THEN RAISE EXCEPTION 'tenant A sees another tenant''s rows in %', t; END IF;
        EXECUTE format('SELECT count(*) FROM platform.%I', t) INTO n;
        IF n = 0 THEN RAISE EXCEPTION 'tenant A does not see its own rows in %', t; END IF;
        PERFORM pg_temp.refused('42501', format('INSERT INTO platform.%I (tenant_id) VALUES (%L)', t, b));
        PERFORM pg_temp.refused('42501', format('DELETE FROM platform.%I', t));
        PERFORM pg_temp.refused('42501', format('TRUNCATE platform.%I', t));
    END LOOP;
    -- with a tenant set, the directory shows that tenant's unpublished rows too, and not the other tenant's published ones
    IF (SELECT count(*) FROM platform.design_system_directory) <> 2 THEN RAISE EXCEPTION 'tenant A directory rows'; END IF;

    -- a published version is immutable
    PERFORM pg_temp.refused('42501', 'UPDATE platform.design_system_version SET tokens_css = ''x''');
    -- tenants A cannot reach B's rows to change them
    UPDATE platform.design_system SET label = 'x' WHERE tenant_id = b;
    IF FOUND THEN RAISE EXCEPTION 'tenant A changed tenant B''s design system'; END IF;
    -- own tenant_id, parent of tenant B
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.design_system_version (tenant_id, design_system_id, version, canonical_version, reason, label, input, tokens_css, tokens_json, manifest_json) VALUES (%L, %L, ''2.0.0'', ''2.0.0'', ''PUBLISH'', ''x'', ''{}'', '''', ''{}'', ''{}'')',
        a, pg_temp.id('d0000000', 'b0')));
    PERFORM pg_temp.refused('23503', format(
        'INSERT INTO platform.design_system_directory (system_id, tenant_id, tenant_key, published) VALUES (%L, %L, ''design-test-a'', true)',
        'design-test-b--x', a));
END
$$;

-- Constraints the application relies on (still tenant A)
DO $$
DECLARE
    a constant uuid := pg_temp.id('00000000', 'a0');
    ds constant uuid := pg_temp.id('d0000000', 'a0');
    ver text;
BEGIN
    ver := format('INSERT INTO platform.design_system_version (tenant_id, design_system_id, version, canonical_version, reason, label, input, tokens_css, tokens_json, manifest_json) VALUES (%L, %L, %%L, ''1.0.0'', ''PUBLISH'', ''x'', %%L, '''', ''{}'', ''{}'')', a, ds);
    -- one version number once per system
    PERFORM pg_temp.refused('23505', format(ver, '1.0.0', '{}'));
    PERFORM pg_temp.refused('23514', format(ver, '../x', '{}'));
    PERFORM pg_temp.refused('23514', format(ver, '2.0.0', '[]'));
    PERFORM pg_temp.refused('23514', format(ver, '2.0.0', 'not json'));
    PERFORM pg_temp.refused('23514', 'INSERT INTO platform.design_system_version (tenant_id, design_system_id, version, canonical_version, reason, label, input, tokens_css, tokens_json, manifest_json) VALUES ('
        || quote_literal(a) || ',' || quote_literal(ds) || ', ''3.0.0'', ''3.0.0'', ''OTHER'', ''x'', ''{}'', '''', ''{}'', ''{}'')');

    -- the current pointer must name a published version of that system
    PERFORM pg_temp.refused('23503', 'UPDATE platform.design_system SET current_version = ''9.9.9'' WHERE id = ' || quote_literal(ds));

    -- one live default per tenant; the flag follows the id
    PERFORM pg_temp.refused('23514', format('INSERT INTO platform.design_system (tenant_id, system_id, is_default) VALUES (%L, ''design-test-a--x'', true)', a));
    PERFORM pg_temp.refused('23514', format('INSERT INTO platform.design_system (tenant_id, system_id, is_default) VALUES (%L, ''design-test-a2'', false)', a));
    PERFORM pg_temp.refused('23505', format('INSERT INTO platform.design_system (tenant_id, system_id, is_default) VALUES (%L, ''design-test-a3'', true)', a));
    PERFORM pg_temp.refused('23505', format('INSERT INTO platform.design_system (tenant_id, system_id, is_default) VALUES (%L, ''design-test-a--dark'', false)', a));
    PERFORM pg_temp.refused('23514', format('INSERT INTO platform.design_system (tenant_id, system_id, is_default) VALUES (%L, ''Bad_Id'', true)', a));
    PERFORM pg_temp.refused('23514', 'UPDATE platform.design_system SET widget = ''[]''');
    PERFORM pg_temp.refused('23514', format('UPDATE platform.design_system SET widget = jsonb_build_object(''x'', %L)', repeat('x', 32768)));
    PERFORM pg_temp.refused('23514', 'UPDATE platform.design_system SET draft_input = ''[]''');
    PERFORM pg_temp.refused('23514', 'UPDATE platform.design_system SET label = repeat(''x'', 81)');

    -- fonts: hash format, size must equal the bytes, one file once per tenant
    PERFORM pg_temp.refused('23514', format('INSERT INTO platform.design_system_font (tenant_id, sha256, size_bytes, data) VALUES (%L, ''xyz'', 1, ''\x01'')', a));
    PERFORM pg_temp.refused('23514', format('INSERT INTO platform.design_system_font (tenant_id, sha256, size_bytes, data) VALUES (%L, %L, 2, ''\x01'')', a, repeat('b', 64)));
    PERFORM pg_temp.refused('23514', format('INSERT INTO platform.design_system_font (tenant_id, sha256, size_bytes, data) VALUES (%L, %L, 0, ''\x'')', a, repeat('b', 64)));
    PERFORM pg_temp.refused('23505', format('INSERT INTO platform.design_system_font (tenant_id, sha256, size_bytes, data) VALUES (%L, %L, 1, ''\x01'')', a, repeat('a', 64)));
    UPDATE platform.design_system_font SET published_at = NULL;
    IF NOT FOUND THEN RAISE EXCEPTION 'a font cannot be unpublished'; END IF;

    -- soft removal: the system and its directory row are marked, the versions stay; the slug stays reserved
    UPDATE platform.design_system_directory SET published = false WHERE system_id = 'design-test-a';
    UPDATE platform.design_system SET deleted_at = now() WHERE id = ds;
    UPDATE platform.design_system_font SET deleted_at = now();
    IF (SELECT count(*) FROM platform.design_system_version WHERE design_system_id = ds) <> 1 THEN
        RAISE EXCEPTION 'a removed system lost its versions';
    END IF;
    PERFORM pg_temp.refused('23505', format('INSERT INTO platform.design_system (tenant_id, system_id, is_default) VALUES (%L, ''design-test-a'', true)', a));
    -- a removed default makes room for a new live default under another id
    EXECUTE format('INSERT INTO platform.design_system (tenant_id, system_id, is_default) VALUES (%L, ''design-test-a4'', true)', a);
END
$$;

ROLLBACK;
\echo design-system isolation and constraint checks passed
