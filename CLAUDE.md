# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A Flyway-based PostgreSQL migration repository. Schema (DDL) and data (DML) changes are versioned SQL files under `db/migrations/`, applied by a small Java CLI (`MigrationRunner`) driven from Gradle tasks. The README is an upstream Flyway/GitHub Actions demo; the real operating instructions are in `QUICKSTART` and `CLIENT_HANDOFF_CHECKLIST`.

Requires Java 25 (`sourceCompatibility` in `build.gradle`) and Docker for the local database.

## Commands

Run from the repo root. Use `.\gradlew.bat` on Windows or `./gradlew` elsewhere.

```powershell
docker compose up -d postgres          # local Postgres 18 on 127.0.0.1:5432, db "mydb", user/pass postgres/postgres
docker compose ps                      # wait for "healthy"
.\gradlew.bat ddlInfo                  # migration status, DDL stream
.\gradlew.bat ddlMigrate               # apply pending DDL
.\gradlew.bat dmlInfo / dmlMigrate     # same for DML stream
.\gradlew.bat dbMigrateAll             # DDL then DML
.\gradlew.bat dbVerify                 # validate both history tables
.\gradlew.bat clean build              # compile + jar
docker compose down -v                 # stop and wipe the local DB volume
```

Other entry points:

- Run the CLI directly after `classes`: `java -cp <runtime classpath> com.byteflock.platformdb.cli.MigrationRunner --stream ddl --action migrate`. Actions: `info`, `validate`, `migrate`, `verify`. `--stream` is `ddl` or `dml`; omit it only for `info`/`validate`/`migrate` to run both streams, and `verify` takes no stream.
- Single-stream validation: `.\gradlew.bat ddlValidate` / `dmlValidate`.
- There are no test sources yet. `build.gradle` declares JUnit 4 and Testcontainers, but `src/test` does not exist, so `test` runs nothing and there is no single-test command to run.

## Architecture (the big picture)

**Two independent migration streams.** `MigrationRunner.createFlywayForStream()` builds one Flyway instance per stream:

| Stream | Location | History table |
|---|---|---|
| `ddl` | `filesystem:db/migrations/ddl` | `flyway_ddl_history` |
| `dml` | `filesystem:db/migrations/dml` | `flyway_dml_history` |

Each stream is tracked separately, so DDL and DML can be deployed on their own cadence. Flyway scans recursively, so `versioned/` and `repeatable/` subfolders under each stream are both picked up. Only `versioned/` has files today; `repeatable/` contains just `.gitkeep`.

**Gradle is a thin wrapper.** Every `*Info`/`*Migrate`/`*Validate`/`dbVerify` task forks a new `java` process running `MigrationRunner` with the project's runtime classpath (`runMigration()` helper in `build.gradle`). Exit code non-zero fails the Gradle task. The Flyway Gradle plugin is deliberately not used.

**Configuration is environment variables only.** `MigrationRunner` reads `DB_URL`, `DB_USER`, `DB_PASSWORD`, and `ENVIRONMENT` from the process environment, with defaults pointing at local `mydb`/`postgres`. Nothing loads `.env` automatically: `.env.example` is documentation, and values must be exported into the shell before running Gradle. `ENVIRONMENT` is only printed by `verify`.

**Baselining is on for both streams.** `baselineOnMigrate(true)` with baseline version `0` means that migrating a non-empty database with no history table gets a baseline row instead of failing. Keep this in mind when pointing the tool at an existing database.

**Migrations are immutable once applied.** Fixes go in new files. The client checklist's rule is compensating migrations (write a new forward migration that reverses the old one) rather than editing or deleting applied scripts. `validateOnMigrate(true)` and `outOfOrder(false)` enforce this: edited or out-of-order files fail the migrate.

**Naming and ordering.** Files are `V<yyyyMMddNNNN>__<description>.sql` (e.g. `V202612120001__initial_schema.sql`). Each stream's versions are independent, so a DML file must still be numbered after any DDL it depends on. The DML seed scripts state their DDL dependency in a `-- Requires:` header comment, but nothing enforces that ordering across streams. `dbMigrateAll` runs DDL first for this reason.

**Current schema.** `platform.tenant` (UUID PK, unique `tenant_key`, status, audit columns) is the only table. DML seeds three tenants and adds a fourth (`qa-team`). Both seed files use `ON CONFLICT (tenant_key) DO NOTHING`, so re-running is safe.

## Gotchas

- Everything for non-local environments lives in `deploy/` and is not in use yet (local only). See `deploy/README.md`.
- Local credentials are `postgres`/`postgres` in `compose.yaml` and the `.env.example` defaults. Those are local-only; production values belong in an untracked `.env.production`.
- Gradle uses the relative path `db/migrations/...`, so run tasks from the repo root, not from a subfolder.
- `.gitignore` excludes `gradle/wrapper/gradle-wrapper.jar`, but the wrapper jar exists in the working tree and the repo is not yet committed beyond one initial commit. Check `git status` before assuming a file is tracked.
