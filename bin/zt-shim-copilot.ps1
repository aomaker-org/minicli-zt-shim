#Requires -Version 7.0
[CmdletBinding()]
param(
    [switch]$Intercept,
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ForwardArgs
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# bin/zt-shim-copilot.ps1 (v0.0.1) — Independent Zero-Trust Shim for Copilot in user-mode PS7
$AgentId  = 'copilot-ps7'
$RootDir  = if ($env:ZT_ROOT) { $env:ZT_ROOT } else { Join-Path (Get-Location) '.zt-shim' }
$OutDir   = [System.IO.Path]::GetFullPath((Join-Path $RootDir "out/$AgentId"))
$AuditDir = [System.IO.Path]::GetFullPath((Join-Path $RootDir 'audit'))
$AuditLog = Join-Path $AuditDir "$AgentId.ndjson"

New-Item -ItemType Directory -Force -Path $OutDir, $AuditDir | Out-Null

$AllowBins = @('uv', 'python', 'lean', 'lake')

function Write-ZtAudit {
    param([string]$Op, [string]$RelPath, [string]$Sha256, [string]$Status, [string]$Detail = '')
    $rec = [ordered]@{
        schema   = 'zt-shim.v0.0.1'
        ts       = [DateTime]::UtcNow.ToString('o')
        agent    = $AgentId
        op       = $Op
        rel_path = $RelPath
        sha256   = $Sha256
        status   = $Status
        detail   = $Detail
    }
    $json = $rec | ConvertTo-Json -Compress
    Add-Content -Path $AuditLog -Value $json -Encoding utf8NoBOM
    Write-Output $json
}

function Resolve-ZtRelPath {
    param([string]$RawPath)
    if ([string]::IsNullOrWhiteSpace($RawPath) -or $RawPath.Contains("`0")) { throw 'empty_or_nul_path' }
    if ($RawPath.StartsWith('/') -or $RawPath.StartsWith('\') -or $RawPath.Contains(':')) { throw 'unsafe_root_or_drive' }
    $parts = $RawPath -split '[/\\]'
    foreach ($p in $parts) {
        if ($p -eq '..' -or $p -eq '.') { throw 'path_traversal_blocked' }
    }
    $candidate = [System.IO.Path]::GetFullPath((Join-Path $OutDir ($parts -join [System.IO.Path]::DirectorySeparatorChar)))
    if (-not $candidate.StartsWith($OutDir + [System.IO.Path]::DirectorySeparatorChar)) {
        throw 'sandbox_escape_blocked'
    }
    return $candidate
}

if ($Intercept) {
    $rawInput = [Console]::In.ReadToEnd()
    try {
        $call = $rawInput | ConvertFrom-Json -AsHashtable
        $op = [string]$call['op']

        if ($op -eq 'write_file') {
            $rel = [string]$call['path']
            $target = Resolve-ZtRelPath -RawPath $rel
            $parent = Split-Path -Parent $target
            New-Item -ItemType Directory -Force -Path $parent | Out-Null
            $bytes = [System.Text.Encoding]::UTF8.GetBytes([string]$call['content'])
            [System.IO.File]::WriteAllBytes($target, $bytes)
            $hash = ([System.BitConverter]::ToString([System.Security.Cryptography.SHA256]::HashData($bytes))).Replace('-', '').ToLowerInvariant()
            Write-ZtAudit -Op 'write_file' -RelPath $rel -Sha256 $hash -Status 'OK'
        }
        elseif ($op -eq 'run_cmd') {
            $bin = [string]$call['bin']
            if ($AllowBins -notcontains $bin) { throw "disallowed_binary:$bin" }
            $cmdArgs = @($call['args'] | ForEach-Object { [string]$_ })
            Push-Location $OutDir
            try {
                $stdout = (& $bin @cmdArgs 2>&1 | Out-String)
                $code = $LASTEXITCODE
            }
            finally { Pop-Location }
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($stdout)
            $hash = ([System.BitConverter]::ToString([System.Security.Cryptography.SHA256]::HashData($bytes))).Replace('-', '').ToLowerInvariant()
            $st = if ($code -eq 0) { 'OK' } else { "EXIT_$code" }
            Write-ZtAudit -Op 'run_cmd' -RelPath $bin -Sha256 $hash -Status $st
        }
        else {
            throw "unknown_op:$op"
        }
    }
    catch {
        Write-ZtAudit -Op 'reject' -RelPath '' -Sha256 '' -Status 'DENIED' -Detail $_.Exception.Message
        exit 1
    }
    exit 0
}

$env:ZT_SHIM_VERSION = '0.0.0'
$env:ZT_AGENT_ID     = $AgentId
$env:ZT_OUT_DIR      = $OutDir
$env:ZT_AUDIT_LOG    = $AuditLog

Write-Host "[zt-shim v0.0.1] Launching Copilot (namespace=$AgentId, sandbox=$OutDir)" -ForegroundColor Cyan
if (Get-Command copilot -ErrorAction SilentlyContinue) {
    & copilot @ForwardArgs
} elseif (Get-Command gh -ErrorAction SilentlyContinue) {
    & gh copilot @ForwardArgs
} else {
    Write-Warning "Neither 'copilot' nor 'gh' found in PATH. Use -Intercept to test shim envelopes."
}
