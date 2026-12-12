# deploy/ (not in use yet)

Everything for running migrations outside your laptop. The project currently has **only the local environment**, so nothing here is wired into CI or run.

| Path | What it is | Use when |
|---|---|---|
| `compose.vps.yaml` | Postgres + migrator stack for a single VPS | First VPS exists |
| `ops/bootstrap/roles.sql` | One-time roles: `platform_migrator` (owns schema) and `platform_app` (no DDL) | Each new database, run as admin |
| `environments/*.env.example` | Connection templates per environment (no secrets) | Each new environment |
| `scripts/migrate.ps1` | Operator runner for one environment | Running against a non-local DB by hand |
| `github/migrate.yml` | Manual migrate workflow with prod backup | GitHub Environments and a self-hosted runner exist |

To activate: move `github/migrate.yml` to `.github/workflows/`, create the GitHub Environments, and test each file against a throwaway database first.

Nothing here has been run against a real server.
