
# OpenCore - File Scanner
# Uses ClamAV to scan files and folders.
# This script does not delete infected files.

param(
    [Parameter(Mandatory = $true)]
    [string]$Target
)

$ErrorActionPreference = "Stop"

$ClamAVDir = "C:\Program Files\ClamAV"
$ClamScan = Join-Path $ClamAVDir "clamscan.exe"
$DatabaseDir = Join-Path $env:ProgramData "OpenCore\database"

Write-Host "================================="
Write-Host "       OpenCore Antivirus"
Write-Host "================================="

if (!(Test-Path $ClamScan)) {
    Write-Error "ClamAV scanner not found."
    exit 2
}

if (!(Test-Path $DatabaseDir) -or
    !(Get-ChildItem $DatabaseDir -File -ErrorAction SilentlyContinue)) {
    Write-Error "Virus database missing. Run update-db.ps1 first."
    exit 2
}

if (!(Test-Path $Target)) {
    Write-Error "Target does not exist: $Target"
    exit 2
}

Write-Host "Scanning: $Target"
Write-Host "Please wait..."

& $ClamScan `
    "--database=$DatabaseDir" `
    "--infected" `
    "--recursive" `
    "--no-summary" `
    $Target

$result = $LASTEXITCODE

switch ($result) {
    0 {
        Write-Host "Scan completed. No threats detected."
    }
    1 {
        Write-Warning "Threats detected! Review the results."
    }
    default {
        Write-Error "Scanner error. Exit code: $result"
    }
}

exit $result
