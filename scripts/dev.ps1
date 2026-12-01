$ErrorActionPreference = "Stop"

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

Write-Host "Starting Quello API (http://localhost:8000) and Web (http://localhost:3000)..." -ForegroundColor Cyan

# Use python -m uvicorn directly so moved Windows venv shims remain functional.
$ApiProc = Start-Process -FilePath $Python `
    -ArgumentList "-m", "uvicorn", "app.main:app", "--reload", "--host", "0.0.0.0", "--port", "8000" `
    -WorkingDirectory $ApiDir `
    -NoNewWindow -PassThru

$WebProc = Start-Process -FilePath "npm.cmd" `
    -ArgumentList "run", "dev" `
    -WorkingDirectory $WebDir `
    -NoNewWindow -PassThru

try {
    Wait-Process -Id $ApiProc.Id, $WebProc.Id
} finally {
    if ($ApiProc -and -not $ApiProc.HasExited) { Stop-Process -Id $ApiProc.Id -Force -ErrorAction SilentlyContinue }
    if ($WebProc -and -not $WebProc.HasExited) { Stop-Process -Id $WebProc.Id -Force -ErrorAction SilentlyContinue }
}
