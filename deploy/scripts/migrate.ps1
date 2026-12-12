# Run migrations against one environment from an operator machine.
# Usage:
#   .\scripts\migrate.ps1 -Environment qa -Action info
#   .\scripts\migrate.ps1 -Environment qa -Action migrate
#   .\scripts\migrate.ps1 -Environment uat -Action verify
# Reads deploy/environments/<env>.env (git-ignored). DB_PASSWORD may come from the file or be set in the shell.
# NOTE: deploy/ is not in use yet (local only). Kept for the first VPS environment.
# CI does not use this script; it sets the same variables from GitHub Environment secrets.

param(
    [Parameter(Mandatory)]
    [ValidateSet('local', 'qa', 'uat', 'prod')]
    [string]$Environment,

    [ValidateSet('info', 'migrate', 'verify')]
    [string]$Action = 'info'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $repoRoot

$envFile = Join-Path 'deploy/environments' "$Environment.env"
if (-not (Test-Path $envFile)) {
    throw "Missing $envFile. Copy deploy/environments/$Environment.env.example to $envFile and fill in the connection details."
}

Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
        [Environment]::SetEnvironmentVariable($Matches[1], $Matches[2].Trim(), 'Process')
    }
}

# Guard: the file's ENVIRONMENT must match the target the operator asked for.
if ($env:ENVIRONMENT -ne $Environment) {
    throw "ENVIRONMENT in $envFile is '$($env:ENVIRONMENT)', expected '$Environment'."
}

if ($Environment -ne 'local' -and -not $env:DB_PASSWORD) {
    $secure = Read-Host "DB_PASSWORD for $Environment" -AsSecureString
    $env:DB_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
}

$task = switch ($Action) {
    'info'    { 'dbInfo' }
    'migrate' { 'dbMigrateAll' }
    'verify'  { 'dbVerify' }
}

Write-Host "Running $task against $Environment ($env:DB_URL)"
& .\gradlew.bat $task
exit $LASTEXITCODE
