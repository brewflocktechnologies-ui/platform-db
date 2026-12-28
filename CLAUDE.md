# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A Flyway-based PostgreSQL migration repository. Schema (DDL) and data (DML) changes are versioned SQL files under `db/migrations/`, applied by a small Java CLI (`MigrationRunner`) driven from Gradle tasks. The README is an upstream Flyway/GitHub Actions demo; the real operating instructions are in `QUICKSTART` and `CLIENT_HANDOFF_CHECKLIST`.

Requires Java 25 (`sourceCompatibility` in `build.gradle`) and Docker for the local database.

## Skills

Skills live in the central `platform-skills` plugin ([brewflocktechnologies-ui/platform-skills](https://github.com/brewflocktechnologies-ui/platform-skills)), not in this repository. Load it with `claude --plugin-dir <your clone>`, or set `CLAUDE_CODE_PLUGIN_DIRS` to the clone. Invoke a skill as `platform-skills:<name>`. For this repository: `platform-skills:flyway-migration`.

## Branches and pull requests

Always create the story branch `story/<KEY>` from the latest `origin/dev`, and open its pull request against `dev` (`gh pr create --base dev`; GitHub's default is still `main`). Never branch from or open a pull request against `main`; moving `dev` into `main` is a separate step, done only when asked.

## Commands

This repository has no compose file. The database server comes from the platform stack: run the `docker compose` lines in `INFRA\platform-infra`, and the Gradle lines from this repo's root. Use `.\gradlew.bat` on Windows or `./gradlew` elsewhere. `docker compose up -d` there also applies pending migrations from this checkout and then `roles.sql`.

```powershell
docker compose up -d postgres          # local Postgres 18 on 127.0.0.1:5432, db "platform", user/pass postgres/postgres
docker compose ps                      # wait for "healthy"
.\gradlew.bat ddlInfo                  # migration status, DDL stream
.\gradlew.bat ddlMigrate               # apply pending DDL
.\gradlew.bat dmlInfo / dmlMigrate     # same for DML stream
.\gradlew.bat dbMigrateAll             # DDL then DML
.\gradlew.bat dbVerify                 # validate both history tables
.\gradlew.bat clean build              # compile + jar
docker compose rm -sf postgres; docker volume rm platform-db_postgres_data   # in the stack folder: WIPES the local database
```

Other entry points:

- Run the CLI directly after `classes`: `java -cp <runtime classpath> com.byteflock.platformdb.cli.MigrationRunner --stream ddl --action migrate`. Actions: `info`, `validate`, `migrate`, `verify`. `--stream` is `ddl` or `dml`; omit it only for `info`/`validate`/`migrate` to run both streams, and `verify` takes no stream.
- Single-stream validation: `.\gradlew.bat ddlValidate` / `dmlValidate`.
- `.\gradlew.bat dbInfo` shows status for both streams (wraps `ddlInfo` and `dmlInfo`).
- `db/tests/rls.sql` checks isolation and the application role's limits; CI runs it after `roles.sql`. Run it against any database with `psql -v ON_ERROR_STOP=1 -f`; it rolls back.
- There are no Java test sources yet. `build.gradle` declares JUnit 4 and Testcontainers, but `src/test` does not exist, so `test` runs nothing and there is no single-test command to run.

## Architecture (the big picture)

**Two independent migration streams.** `MigrationRunner.createFlywayForStream()` builds one Flyway instance per stream:

| Stream | Location | History table |
|---|---|---|
| `ddl` | `filesystem:db/migrations/ddl` | `flyway_ddl_history` |
| `dml` | `filesystem:db/migrations/dml` | `flyway_dml_history` |

Each stream is tracked separately, so DDL and DML can be deployed on their own cadence. Flyway scans recursively, so `versioned/` and `repeatable/` subfolders under each stream are both picked up. Only `versioned/` has files today; `repeatable/` contains just `.gitkeep`.

**Gradle is a thin wrapper.** Every `*Info`/`*Migrate`/`*Validate`/`dbVerify` task is a `JavaExec` running `MigrationRunner` on the project's runtime classpath (`migrationTask()` helper in `build.gradle`). A non-zero exit fails the task. Don't switch these back to `ProcessBuilder` with `inheritIO`: it hung when the output was piped. The Flyway Gradle plugin is deliberately not used.

**Configuration is environment variables only.** `MigrationRunner` reads `DB_URL`, `DB_USER`, `DB_PASSWORD`, and `ENVIRONMENT` from the process environment. `ENVIRONMENT` must be `local`, `stage`, `qa`, `uat` or `prod`; anything else fails at startup. Only `local` falls back to dev defaults (`platform`/`postgres`). For any other environment, `DB_URL`, `DB_USER` and `DB_PASSWORD` are required and the runner fails fast if one is missing. Nothing loads `.env` automatically: `.env.example` is documentation, and values must be exported into the shell before running Gradle.

**Baselining is restricted.** `baselineOnMigrate` is off for DDL. DML baselines only if `flyway_ddl_history` already exists (DDL and DML share the default schema), or if `BASELINE_ON_MIGRATE=true` is set for a one-time adoption. `cleanDisabled(true)` is set on both streams, so `flyway clean` cannot run.

**Migrations are immutable once applied.** Fixes go in new files. The client checklist's rule is compensating migrations (write a new forward migration that reverses the old one) rather than editing or deleting applied scripts. `validateOnMigrate(true)` and `outOfOrder(false)` enforce this: edited or out-of-order files fail the migrate.

**Naming and ordering.** Files are `V<table#>.<script#>__<table>_<ctx>.sql`, e.g. `V1.1__tenant_ddl.sql`, `V1.2__tenant_index.sql`, `V2.1__<table2>_ddl.sql`. The number before the dot is the table's position, so it counts tables; the number after is the script order within that table. Keep the `__` separator (Flyway requires it). Each stream's versions are independent, so a DML file must still be numbered after any DDL it depends on. A DML seed script states its DDL dependency in a `-- Requires:` header comment, but nothing enforces that ordering across streams. `dbMigrateAll` runs DDL first for this reason.

**Current schema.** 42 tables in schema `platform` of database `platform`: tenants, users, plans, roles, organizations, workspaces, subscriptions, audit, outbox and idempotency requests (PRODUCTOPS-9 and 11), and 16 `chat_*` tables (PRODUCTOPS-17; `chat_widget_config`, the per-site widget settings, PRODUCTOPS-40), and 5 `design_*` tables for the design studio (removal is soft: the application role never has DELETE; `design_system_directory` has the `public_lookup` read policy for requests without a tenant; `db/tests/design_rls.sql`). `tenant` has row-level security on its own id; `member_read`, `own_memberships` and `own_requests` are the only policies scoped by `app.user_id`. Plan contents are reference data (dml V10.1). `vendor-databases.sql` creates the Keycloak and Unleash databases. `db/tests/chat_rls.sql` checks the chat tables and asserts their exact count, so a new chat table needs a fixture row per tenant there. Table rights are granted per table to `platform_app_rw` in the migrations; the login `platform_app` is a member (`deploy/ops/bootstrap/roles.sql`). A database that still has an older Flyway history must be dropped and recreated, or `validate` fails on the missing files.

Every new tenant-owned table carries `tenant_id` with forced row-level security (platform-wide contract). `tenant`, `platform_user`, `external_identity` and the reference tables are global.

**Image and CI.** The root `Dockerfile` builds a migrator image from `gradle installDist`; its entrypoint is `MigrationRunner`, so run it with `--action`. `.github/workflows/ci.yml` runs on every PR: it checks migration file names, migrates an empty Postgres 18, verifies, and fails if a second run applies anything. `settings.gradle` pins the root project name to `platform-db`, which the install path depends on.

## Gotchas

- Everything for non-local environments lives in `deploy/` and is not in use yet (local only). See `deploy/README.md`.
- Local credentials are `postgres`/`postgres` in the platform stack's compose file and the `.env.example` defaults. Those are local-only. Non-local values come from git-ignored `deploy/environments/*.env` files or CI secrets, never from committed files.
- Gradle uses the relative path `db/migrations/...`, so run tasks from the repo root, not from a subfolder.
- Line endings: `.gitattributes` stores text as LF; only `*.bat`, `*.cmd` and `*.ps1` are CRLF. Keep `gradlew` LF and `100755` in git, or the Linux Docker build and CI fail.
- `gradle/wrapper/gradle-wrapper.jar` is tracked. It is not ignored.
- Server settings (`track_io_timing`, `log_min_duration_statement`) are `-c` flags on the postgres `command` in the platform stack's compose file and `deploy/compose.vps.yaml`; changing them recreates the container (the data volume is kept). Session limits for the application (`statement_timeout`, `lock_timeout`, `idle_in_transaction_session_timeout`) are `ALTER ROLE platform_app SET ...` in `deploy/ops/bootstrap/roles.sql`, not server-wide, so migrations stay unlimited.
