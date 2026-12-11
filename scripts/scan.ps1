
param(
    [Parameter(Mandatory = $true)]
    [string]$Target
)

$ErrorActionPreference = "Stop"

$ClamAVDir = "C:\Program Files\ClamAV"
$ClamScan = Join-Path $ClamAVDir "clamscan.exe"
$DatabaseDir = Join-Path $env:ProgramData "OpenCore\database"
$LogDir = Join-Path $env:ProgramData "OpenCore\logs"

if (!(Test-Path $ClamScan)) {
    Write-Error "ClamAV scanner not found."
    exit 2
}

if (!(Test-Path $DatabaseDir) -or
    !(Get-ChildItem $DatabaseDir -File -ErrorAction SilentlyContinue)) {
    Write-Error "Malware database missing. Run update-db.ps1 first."
    exit 2
}

if (!(Test-Path $Target)) {
    Write-Error "Target does not exist: $Target"
    exit 2
}

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

$LogFile = Join-Path $LogDir ("scan-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".log")

Write-Host "================================="
Write-Host "       OpenCore Antivirus"
Write-Host "================================="
Write-Host "Scanning: $Target"
Write-Host "Log: $LogFile"

& $ClamScan `
    "--database=$DatabaseDir" `
    "--infected" `
    "--recursive" `
    "--log=$LogFile" `
    $Target

$result = $LASTEXITCODE

switch ($result) {
    0 {
        Write-Host "SCAN STATUS: CLEAN"
        exit 0
    }
    1 {
        Write-Warning "SCAN STATUS: THREATS DETECTED"
        exit 1
    }
    default {
        Write-Warning "SCAN STATUS: ERROR OR INCOMPLETE"
        exit 2
    }
}
