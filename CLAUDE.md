# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A Flyway-based PostgreSQL migration repository. Schema (DDL) and data (DML) changes are versioned SQL files under `db/migrations/`, applied by a small Java CLI (`MigrationRunner`) driven from Gradle tasks. The README is an upstream Flyway/GitHub Actions demo; the real operating instructions are in `QUICKSTART` and `CLIENT_HANDOFF_CHECKLIST`.

Requires Java 25 (`sourceCompatibility` in `build.gradle`) and Docker for the local database.

## Commands

This repository has no compose file. The database server comes from the platform stack: run the `docker compose` lines in `INFRA\platform-infra`, and the Gradle lines from this repo's root. Use `.\gradlew.bat` on Windows or `./gradlew` elsewhere. `docker compose up -d` there also applies pending migrations from this checkout and then `roles.sql`.

```powershell
docker compose up -d postgres          # local Postgres 18 on 127.0.0.1:5432, db "mydb", user/pass postgres/postgres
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
- There are no test sources yet. `build.gradle` declares JUnit 4 and Testcontainers, but `src/test` does not exist, so `test` runs nothing and there is no single-test command to run.

## Architecture (the big picture)

**Two independent migration streams.** `MigrationRunner.createFlywayForStream()` builds one Flyway instance per stream:

| Stream | Location | History table |
|---|---|---|
| `ddl` | `filesystem:db/migrations/ddl` | `flyway_ddl_history` |
| `dml` | `filesystem:db/migrations/dml` | `flyway_dml_history` |

Each stream is tracked separately, so DDL and DML can be deployed on their own cadence. Flyway scans recursively, so `versioned/` and `repeatable/` subfolders under each stream are both picked up. Only `versioned/` has files today; `repeatable/` contains just `.gitkeep`.

**Gradle is a thin wrapper.** Every `*Info`/`*Migrate`/`*Validate`/`dbVerify` task is a `JavaExec` running `MigrationRunner` on the project's runtime classpath (`migrationTask()` helper in `build.gradle`). A non-zero exit fails the task. Don't switch these back to `ProcessBuilder` with `inheritIO`: it hung when the output was piped. The Flyway Gradle plugin is deliberately not used.

**Configuration is environment variables only.** `MigrationRunner` reads `DB_URL`, `DB_USER`, `DB_PASSWORD`, and `ENVIRONMENT` from the process environment. `ENVIRONMENT` must be `local`, `qa`, `uat` or `prod`; anything else fails at startup. Only `local` falls back to dev defaults (`mydb`/`postgres`). For any other environment, `DB_URL`, `DB_USER` and `DB_PASSWORD` are required and the runner fails fast if one is missing. Nothing loads `.env` automatically: `.env.example` is documentation, and values must be exported into the shell before running Gradle.

**Baselining is restricted.** `baselineOnMigrate` is off for DDL. DML baselines only if `flyway_ddl_history` already exists (DDL and DML share the default schema), or if `BASELINE_ON_MIGRATE=true` is set for a one-time adoption. `cleanDisabled(true)` is set on both streams, so `flyway clean` cannot run.

**Migrations are immutable once applied.** Fixes go in new files. The client checklist's rule is compensating migrations (write a new forward migration that reverses the old one) rather than editing or deleting applied scripts. `validateOnMigrate(true)` and `outOfOrder(false)` enforce this: edited or out-of-order files fail the migrate.

**Naming and ordering.** Files are `V<table#>.<script#>__<table>_<ctx>.sql`, e.g. `V1.1__tenant_ddl.sql`, `V1.2__tenant_index.sql`, `V2.1__<table2>_ddl.sql`. The number before the dot is the table's position, so it counts tables; the number after is the script order within that table. Keep the `__` separator (Flyway requires it). Each stream's versions are independent, so a DML file must still be numbered after any DDL it depends on. The DML seed scripts state their DDL dependency in a `-- Requires:` header comment, but nothing enforces that ordering across streams. `dbMigrateAll` runs DDL first for this reason.

**Current schema.** All 26 tables live in the `platform` schema:
- V1: `tenant` (UUID PK, unique `tenant_key`, status, audit columns), with indexes in `V1.2`.
- V2–V6: the foundation tables from Plane PRODUCTOPS-1 (`organization`, `platform_user`, `role`, `workspace`, `subscription`). The ERD in that ticket lists more tables than its DDL defines; those are not created.
- V7–V26: the 20 chat tables from PRODUCTOPS-5, each with DDL, index and RLS scripts. RLS is forced and keyed on `app.tenant_id`.
- V27.1: one index per foreign key, leading on the full key column set. It is numbered after the tables because `outOfOrder(false)` rejects a new file below the highest applied version. A new foreign key needs its index in the same change. The script uses `CREATE INDEX IF NOT EXISTS`. On a database that already holds data, build these indexes with `CREATE INDEX CONCURRENTLY` first (see the header of the script). Don't use CONCURRENTLY inside Flyway: it hangs, because Flyway keeps a transaction open.

Every table has `created_by` and `updated_by`; chat tables also have `comments`. Chat tables reference `platform.tenant`, but `workspace_id` and `user_id` are plain uuid columns with no FK until the ticket's review gates are resolved.

DML seeds three tenants and adds a fourth (`qa-team`). Both seed files use `ON CONFLICT (tenant_key) DO NOTHING`, so re-running is safe.

**Image and CI.** The root `Dockerfile` builds a migrator image from `gradle installDist`; its entrypoint is `MigrationRunner`, so run it with `--action`. `.github/workflows/ci.yml` runs on every PR: it checks migration file names, migrates an empty Postgres 18, verifies, and fails if a second run applies anything. `settings.gradle` pins the root project name to `platform-db`, which the install path depends on.

## Gotchas

- Everything for non-local environments lives in `deploy/` and is not in use yet (local only). See `deploy/README.md`.
- Local credentials are `postgres`/`postgres` in the platform stack's compose file and the `.env.example` defaults. Those are local-only. Non-local values come from git-ignored `deploy/environments/*.env` files or CI secrets, never from committed files.
- Gradle uses the relative path `db/migrations/...`, so run tasks from the repo root, not from a subfolder.
- Line endings: `.gitattributes` stores text as LF; only `*.bat`, `*.cmd` and `*.ps1` are CRLF. Keep `gradlew` LF and `100755` in git, or the Linux Docker build and CI fail.
- `gradle/wrapper/gradle-wrapper.jar` is tracked. It is not ignored.
- Server settings (`track_io_timing`, `log_min_duration_statement`) are `-c` flags on the postgres `command` in the platform stack's compose file and `deploy/compose.vps.yaml`; changing them recreates the container (the data volume is kept). Session limits for the application (`statement_timeout`, `lock_timeout`, `idle_in_transaction_session_timeout`) are `ALTER ROLE platform_app SET ...` in `deploy/ops/bootstrap/roles.sql`, not server-wide, so migrations stay unlimited.
