# Environment connection details

One migrator image, promoted through every environment. Only the connection details change.

| Env   | ENVIRONMENT | Where it runs         | Gate                                  |
|-------|-------------|-----------------------|---------------------------------------|
| local | `local`     | Docker Desktop        | Developer, after approval form        |
| qa    | `qa`        | VPS                   | Automatic on merge to `main` (CI)     |
| uat   | `uat`       | VPS                   | Manual approval (GitHub Environment)  |
| prod  | `prod`      | VPS                   | Manual approval + backup (GitHub Env) |

## Connection details each environment needs

| Name            | Kind   | Where it lives                                  |
|-----------------|--------|-------------------------------------------------|
| `ENVIRONMENT`   | var    | `deploy/environments/<env>.env` or GitHub Env variable |
| `DB_URL`        | var    | same                                            |
| `DB_USER`       | var    | same (the **migrator** role, not admin/app)     |
| `DB_PASSWORD`   | secret | shell prompt, secret store, or GitHub Env secret |

`DB_URL` is the JDBC URL, e.g. `jdbc:postgresql://db.internal:5432/platform`.
The runner refuses to start for any non-local environment that is missing `DB_URL`, `DB_USER` or `DB_PASSWORD`.

## Operator run (from a machine that can reach the DB)

```powershell
copy deploy\environments\qa.env.example deploy\environments\qa.env   # then fill in host and db
.\deploy\scripts\migrate.ps1 -Environment qa -Action info
.\deploy\scripts\migrate.ps1 -Environment qa -Action migrate
```

## Migrator image (what CI deploys)

```powershell
docker build -t platform-db-migrator:local .
docker run --rm -e ENVIRONMENT=qa -e DB_URL=... -e DB_USER=... -e DB_PASSWORD=... platform-db-migrator:local --action migrate
```

## One-time setup per database

Run `deploy/ops/bootstrap/roles.sql` once as the database admin (see that file). After it, migrations run as `platform_migrator`, and the application runs as `platform_app`, which has no DDL rights.
