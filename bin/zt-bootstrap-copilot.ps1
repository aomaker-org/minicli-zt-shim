#Requires -Version 7.0
[CmdletBinding()]
param(
    [string]$RemoteBase = 'gdrive:transfer/minicli-zt-shim-v0.0.1'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# bin/zt-bootstrap-copilot.ps1 (v0.0.1) — Native user-mode PS7 zero-trust bootstrap for copilot-cli
$PlaneId  = 'copilot-ps7'
$Bundle   = 'minicli-zt-shim-v0.0.1'
$ZtRoot   = Join-Path (Get-Location) '.zt-shim'
$SpecBase = Join-Path $ZtRoot 'spec'
$SpecDir  = Join-Path $SpecBase $Bundle
$OutDir   = Join-Path $ZtRoot "out/$PlaneId"
$AuditDir = Join-Path $ZtRoot 'audit'
$ZipPath  = Join-Path $SpecBase "$Bundle.zip"

New-Item -ItemType Directory -Force -Path $SpecBase, $OutDir, $AuditDir | Out-Null

Write-Host "[$PlaneId] Fetching $Bundle.zip from $RemoteBase..." -ForegroundColor Cyan
& rclone copyto "$RemoteBase/$Bundle.zip" $ZipPath
if ($LASTEXITCODE -ne 0) { throw "rclone failed with exit code $LASTEXITCODE" }

if (Test-Path $SpecDir) { Remove-Item -Recurse -Force $SpecDir }
Expand-Archive -Path $ZipPath -DestinationPath $SpecBase -Force

Write-Host "[$PlaneId] Verifying SHA256SUMS.txt..." -ForegroundColor Cyan
$SumsPath = Join-Path $SpecDir 'SHA256SUMS.txt'
foreach ($line in [System.IO.File]::ReadAllLines($SumsPath)) {
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    $parts = $line -split '\s+', 2
    $expected = $parts[0].ToLowerInvariant()
    $relFile  = $parts[1].Trim()
    $target   = Join-Path $SpecDir ($relFile -replace '/', [System.IO.Path]::DirectorySeparatorChar)
    $bytes    = [System.IO.File]::ReadAllBytes($target)
    $actual   = ([System.BitConverter]::ToString([System.Security.Cryptography.SHA256]::HashData($bytes))).Replace('-', '').ToLowerInvariant()
    if ($actual -ne $expected) {
        throw "SHA-256 mismatch on ${relFile}: expected $expected, got $actual"
    }
    Write-Host "  OK  $relFile" -ForegroundColor Green
}

$env:ZT_PLANE_ID  = $PlaneId
$env:ZT_SPEC_DIR  = $SpecDir
$env:ZT_OUT_DIR   = $OutDir
$env:ZT_AUDIT_LOG = Join-Path $AuditDir "$PlaneId.ndjson"

Write-Host "`n[$PlaneId] Verified. Entry protocol ($SpecDir\AI.md):" -ForegroundColor Cyan
Get-Content -Raw (Join-Path $SpecDir 'AI.md')
