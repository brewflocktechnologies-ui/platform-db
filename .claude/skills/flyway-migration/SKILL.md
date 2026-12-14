---
name: flyway-migration
description: Turn a Plane work item (e.g. PRODUCTOPS-4) into Flyway migration scripts for this repo, apply and check them on local Docker Postgres, get human approval, then commit to story/<workitem> off dev and open a PR. Use when a developer gives a Plane work item key and asks for a migration, DB change, or schema/seed script.
---

# Flyway migration from a Plane work item

Repo: this project (`db/migrations/{ddl,dml}/versioned/`). Read `CLAUDE.md` first. Never edit or delete an applied migration; fixes are new files.

## Inputs

- Work item key, e.g. `PRODUCTOPS-4`. Project id `815a8d50-70f2-42d0-84f7-51083fc05dde`, workspace slug `ai-support-platform`.
- Plane access from `.env` (git-ignored): `PLANE_API_TOKEN`, `PLANE_WORKSPACE_SLUG`, `PLANE_PROJECT_ID`. Never print or commit the token.
- Local DB env vars: `DB_URL`, `DB_USER`, `DB_PASSWORD` (see `.env.example`).

## Steps

1. **Resolve the ticket.** REST API `GET /api/v1/workspaces/{slug}/projects/{project_id}/issues/`, match `sequence_id` to the number after the key. Check the project identifier is `PRODUCTOPS`; stop if not. Read the description.
2. **Extract SQL.** Use the fenced ```` ```sql ```` blocks in the description. Several blocks: ask the human which to use. None: stop and report. Never invent DDL.
3. **Pick the stream.** `CREATE`/`ALTER`/`DROP`/`INDEX` → `ddl`. `INSERT`/`UPDATE`/`DELETE` → `dml`. Mixed → split by stream. Seed data only when the ticket explicitly asks for it.
4. **Name the files.** One table per group of files, one file per concern:
   - `V<table#>.<script#>__<table>_<ctx>.sql`, e.g. `V1.1__tenant_ddl.sql`, `V1.2__tenant_index.sql`, `V2.1__ticket_ddl.sql`.
   - Table number is the next free `<n>` in that stream; script number restarts at 1 per table.
   - Keep `__` between version and description; underscores inside the description.
   - Each file must be a single, idempotent-by-intent script for its concern; no `IF NOT EXISTS` tricks to hide errors.
5. **Create the branch** from the latest `origin/dev`: `story/<workitem>` (e.g. `story/PRODUCTOPS-4`). Do not commit to `dev` or `main`.
6. **Apply locally.** `docker compose up -d postgres` in `INFRA\platform-infra` and wait for healthy. Then:
   - `.\gradlew.bat ddlInfo` / `dmlInfo` (before)
   - `.\gradlew.bat ddlMigrate` / `dmlMigrate` (or `dbMigrateAll`)
   - `.\gradlew.bat dbVerify`
   - Re-run the migrate task: it must be a no-op.
   - Object check: query the DB and confirm every table, column, index, and seed row the SQL should create exists.
   - `.\gradlew.bat clean build`
7. **If anything fails** (Flyway error, failed check): stop. Report the error and the failing file. Leave the work uncommitted. Ask the human whether to fix the SQL and re-run. Do not auto-retry.
8. **Approval gate.** Print a summary in chat: ticket key and title, files created with stream and version, the SQL, check results, and the object check. Wait for the human to type approval. No approval, no commit.
9. **Commit and push.** Commit message: `PRODUCTOPS-4: <ticket title>`, with the migration files only. Push `story/PRODUCTOPS-4`.
10. **Open the PR** with `gh pr create --base dev`. Title: `PRODUCTOPS-4: <ticket title>`. Body: Plane link, file list, check results, and the approval record (the typed approval and time). Never run `gh pr merge`; humans merge.

## Environments

- **Local:** steps 6–8 above.
- **Only local exists today.** Non-local environments are in `deploy/` and are not in use yet; see `deploy/README.md`. Do not run anything against a non-local database until they are set up.
- **When activated:** the image built from the merged commit is promoted through qa, uat and prod, using `deploy/github/migrate.yml` (manual, per environment, with a prod backup).

## Rules

- Applied migrations are immutable. A rollback is a new forward migration that reverses the change.
- Flyway runs with `validateOnMigrate(true)` and `outOfOrder(false)`. A new file with a lower version than an applied one will fail; check the highest version before naming.
- Never touch `main`. Never merge a PR. Never print secrets.
