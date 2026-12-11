
# OpenCore - Malware Database Updater
# Uses the official ClamAV FreshClam updater.

$ErrorActionPreference = "Stop"

$ClamAVDir = "C:\Program Files\ClamAV"
$FreshClam = Join-Path $ClamAVDir "freshclam.exe"
$ConfigFile = Join-Path $ClamAVDir "freshclam.conf"
$DatabaseDir = Join-Path $env:ProgramData "OpenCore\database"

Write-Host "================================="
Write-Host "       OpenCore Database"
Write-Host "================================="

if (!(Test-Path $FreshClam)) {
    Write-Error "FreshClam not found. Install ClamAV first."
    exit 1
}

if (!(Test-Path $ConfigFile)) {
    Write-Error "freshclam.conf not found. Configure it first."
    exit 1
}

New-Item -ItemType Directory -Force -Path $DatabaseDir | Out-Null

Write-Host "Updating malware signatures..."

& $FreshClam "--config-file=$ConfigFile"

if ($LASTEXITCODE -ne 0) {
    Write-Error "Database update failed. Exit code: $LASTEXITCODE"
    exit $LASTEXITCODE
}

Write-Host "Database update completed."
Write-Host "Database location: $DatabaseDir"
