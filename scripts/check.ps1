$ErrorActionPreference = "Stop"
# Mirror the GitHub Actions CI gates locally in fail-fast order.

$Root = Split-Path -Parent $PSScriptRoot
$ApiDir = Join-Path $Root "apps\api"
$WebDir = Join-Path $Root "apps\web"

$Python = Join-Path $ApiDir "venv\Scripts\python.exe"
if (-not (Test-Path $Python)) {
    $Python = Join-Path $ApiDir ".venv\Scripts\python.exe"
}
if (-not (Test-Path $Python)) {
    $Python = "python"
}

Write-Host "==> API lint (flake8)" -ForegroundColor Cyan
Push-Location $ApiDir
try {
    & $Python -m flake8 app/ --select=F,E9
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Write-Host "==> API tests (pytest)" -ForegroundColor Cyan
    & $Python -m pytest -q
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}

Write-Host "==> Web lint (eslint)" -ForegroundColor Cyan
Push-Location $WebDir
try {
    & npm.cmd run lint
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    Write-Host "==> Web typecheck (tsc)" -ForegroundColor Cyan
    $Tsc = Join-Path $WebDir "node_modules\.bin\tsc.cmd"
    if (Test-Path $Tsc) {
        & $Tsc --noEmit
    } else {
        & npx.cmd tsc --noEmit
    }
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}

Write-Host "All verification gates passed." -ForegroundColor Green
