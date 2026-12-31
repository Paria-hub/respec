<#
.SYNOPSIS
    PatchCommand adapter connecting scripts/auto-loop.ps1 to an AI CLI (claude, freebuff, or codex).
    Reads $env:RR_STATE_JSON, builds a compact token-saving prompt with ONLY the error tail,
    and passes it to the selected agent CLI.
#>
[CmdletBinding()]
param(
    [ValidateSet('claude', 'freebuff', 'codex')]
    [string]$Agent = 'claude',

    [string]$StateJson = $env:RR_STATE_JSON,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $StateJson -or -not (Test-Path -LiteralPath $StateJson)) {
    Write-Error "StateJson not found. Pass -StateJson or set `$env:RR_STATE_JSON."
    exit 1
}

$state = Get-Content -LiteralPath $StateJson -Raw | ConvertFrom-Json
$tail = @()
if ($state.PSObject.Properties['error_tail'] -and $state.error_tail) { $tail = @($state.error_tail) }
elseif ($state.PSObject.Properties['stderr_tail'] -and $state.stderr_tail) { $tail = @($state.stderr_tail) }

$tailText = ($tail -join "`n")
$prompt = @"
RECOMP AUTO-LOOP FIX (minimal diff, max 1 targeted fix, no unrelated edits).
Iteration: $($state.iteration)
Status: $($state.status)
Next action: $($state.next_action)
Relevant log tail:
$tailText

Apply the single smallest fix to advance past this error. Explain your change in 1 short line.
"@

if ($DryRun) {
    Write-Host "=== DRY RUN ($Agent) ===" -ForegroundColor Cyan
    Write-Host $prompt
    exit 0
}

$cmdInfo = Get-Command $Agent -ErrorAction SilentlyContinue
if (-not $cmdInfo) {
    Write-Error "Agent CLI '$Agent' is not installed or not in PATH."
    exit 1
}

switch ($Agent) {
    'claude'   { & claude -p $prompt }
    'freebuff' { & freebuff -p $prompt }
    'codex'    { & codex exec $prompt }
}
exit $LASTEXITCODE
