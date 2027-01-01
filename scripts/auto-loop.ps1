<#
.SYNOPSIS
    Closed-loop Build -> Boot -> Log -> Optional Patch harness for Remaster & Recomp Agent.
    Runs a safe, bounded number of iterations, captures build/boot logs, extracts key errors,
    and writes structured state.json for an AI agent (Claude Code, Freebuff, Codex, etc.).
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$WorkDir,

    [Parameter(Mandatory = $true)]
    [string]$BuildCommand,

    [Parameter(Mandatory = $true)]
    [string]$RunCommand,

    [string]$PatchCommand = "",
    [int]$TimeoutSeconds = 15,
    [int]$MaxIterations = 5,
    [switch]$GitCheckpoint,
    [switch]$RevertOnRegress
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $WorkDir)) {
    Write-Error "WorkDir not found: $WorkDir"
    exit 1
}

$workFull = (Resolve-Path -LiteralPath $WorkDir).Path
$hasGitRepo = (Test-Path -LiteralPath (Join-Path $workFull ".git")) -and [bool](Get-Command git -ErrorAction SilentlyContinue)

if ($RevertOnRegress -and $hasGitRepo) {
    Push-Location $workFull
    try {
        $dirty = @(git status --porcelain)
        if ($dirty.Count -gt 0) {
            Write-Error "Refusing -RevertOnRegress on a dirty git working tree. Commit or stash changes first."
            exit 1
        }
    } finally {
        Pop-Location
    }
}

$logDir = Join-Path $workFull "_auto_loop_logs"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$logGitIgnore = Join-Path $logDir ".gitignore"
if (-not (Test-Path -LiteralPath $logGitIgnore)) {
    [System.IO.File]::WriteAllText($logGitIgnore, "*`n", [System.Text.Encoding]::ASCII)
}

function Get-TailLines([string]$FilePath, [int]$Count = 40) {
    if (-not (Test-Path -LiteralPath $FilePath)) { return @() }
    return @(Get-Content -LiteralPath $FilePath -Tail $Count -ErrorAction SilentlyContinue | ForEach-Object { [string]$_ })
}

function Write-State([hashtable]$State) {
    $statePath = Join-Path $logDir "state.json"
    $State | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $statePath -Encoding UTF8
    return $statePath
}

function Stop-ProcessTree([System.Diagnostics.Process]$Proc) {
    if ($null -eq $Proc) { return }
    try {
        if (-not $Proc.HasExited) {
            if (Get-Command taskkill.exe -ErrorAction SilentlyContinue) {
                & taskkill.exe /T /F /PID $Proc.Id 2>$null | Out-Null
            }
            if (-not $Proc.HasExited) {
                try { $Proc.Kill($true) } catch { try { $Proc.Kill() } catch {} }
            }
        }
    } catch {}
}

function Read-TaskBounded($Task, [int]$TimeoutMs = 3000) {
    try {
        if ($Task.Wait($TimeoutMs)) {
            return [string]$Task.Result
        }
    } catch {}
    return ""
}

function Invoke-CmdCaptured([string]$Command, [string]$OutFile, [string]$ErrFile, [string]$Cwd, [int]$TimeoutSec = 0) {
    $tmpBat = Join-Path $logDir ("_run_{0}.cmd" -f [guid]::NewGuid().ToString("N"))
    $oemEnc = [System.Text.Encoding]::GetEncoding([System.Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage)
    [System.IO.File]::WriteAllText($tmpBat, "@echo off`r`n$Command`r`n", $oemEnc)
    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "cmd.exe"
        $psi.Arguments = "/d /c `"`"$tmpBat`"`""
        $psi.WorkingDirectory = $Cwd
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true

        $p = New-Object System.Diagnostics.Process
        $p.StartInfo = $psi
        [void]$p.Start()

        $outTask = $p.StandardOutput.ReadToEndAsync()
        $errTask = $p.StandardError.ReadToEndAsync()

        $exited = if ($TimeoutSec -gt 0) { $p.WaitForExit($TimeoutSec * 1000) } else { $p.WaitForExit(); $true }
        if (-not $exited) {
            Stop-ProcessTree $p
            [void]$p.WaitForExit(3000)
            [System.IO.File]::WriteAllText($OutFile, (Read-TaskBounded $outTask 3000))
            [System.IO.File]::WriteAllText($ErrFile, (Read-TaskBounded $errTask 3000))
            return @{ Exited = $false; ExitCode = $null }
        }
        $p.WaitForExit()
        [System.IO.File]::WriteAllText($OutFile, (Read-TaskBounded $outTask 5000))
        [System.IO.File]::WriteAllText($ErrFile, (Read-TaskBounded $errTask 5000))
        return @{ Exited = $true; ExitCode = $p.ExitCode }
    } finally {
        Remove-Item -LiteralPath $tmpBat -Force -ErrorAction SilentlyContinue
    }
}

function Save-Checkpoint([int]$Iter, [string]$Status) {
    if (-not ($GitCheckpoint -or $RevertOnRegress)) { return }
    if (-not $hasGitRepo) { return }
    Push-Location $workFull
    try {
        git add -A | Out-Null
        git commit -m "auto-loop checkpoint: iter $Iter ($Status)" --allow-empty | Out-Null
    } finally {
        Pop-Location
    }
}

function Restore-LastCheckpoint {
    if (-not $RevertOnRegress) { return }
    if (-not $hasGitRepo) { return }
    Push-Location $workFull
    try {
        git reset --hard HEAD | Out-Null
        Write-Host "Reverted working tree to last passing git checkpoint." -ForegroundColor Yellow
    } finally {
        Pop-Location
    }
}

Write-Host "=== REMASTER & RECOMP AUTO-LOOP ===" -ForegroundColor Cyan
Write-Host "WorkDir       : $workFull"
Write-Host "MaxIterations : $MaxIterations"
Write-Host "Boot Timeout  : ${TimeoutSeconds}s"
Write-Host ""

# Baseline checkpoint before iteration 1 so mid-loop reverts never drop pre-loop state
Save-Checkpoint -Iter 0 -Status "BASELINE"

for ($i = 1; $i -le $MaxIterations; $i++) {
    Write-Host "--- Iteration $i / $MaxIterations ---" -ForegroundColor Yellow

    $buildLog = Join-Path $logDir ("iter{0}_build.log" -f $i)
    $buildErr = Join-Path $logDir ("iter{0}_build_err.log" -f $i)
    $bootOut  = Join-Path $logDir ("iter{0}_boot_out.log" -f $i)
    $bootErr  = Join-Path $logDir ("iter{0}_boot_err.log" -f $i)

    # 1. BUILD
    $buildRes = Invoke-CmdCaptured -Command $BuildCommand -OutFile $buildLog -ErrFile $buildErr -Cwd $workFull -TimeoutSec 0
    $buildExit = $buildRes.ExitCode

    if ($buildExit -ne 0) {
        $tail = @((Get-TailLines $buildLog 25) + (Get-TailLines $buildErr 25))
        $statePath = Write-State @{
            iteration   = $i
            status      = "BUILD_FAILED"
            next_action = "FIX_BUILD"
            build_exit  = $buildExit
            build_log   = $buildLog
            build_err   = $buildErr
            error_tail  = $tail
        }
        Write-Host "BUILD FAILED (exit $buildExit). State: $statePath" -ForegroundColor Red
        if ($i -gt 1) { Restore-LastCheckpoint }

        if ($PatchCommand -and $i -lt $MaxIterations) {
            $env:RR_STATE_JSON = $statePath
            Write-Host "Running PatchCommand hook..." -ForegroundColor Cyan
            Push-Location $workFull
            try {
                cmd /c $PatchCommand
                $patchExit = $LASTEXITCODE
            } finally {
                Pop-Location
            }
            if ($patchExit -ne 0) {
                Write-Host "PatchCommand failed (exit $patchExit). Aborting loop." -ForegroundColor Red
                exit 5
            }
            continue
        }
        exit 2
    }

    Save-Checkpoint -Iter $i -Status "BUILD_PASSED"
    Write-Host "BUILD OK. Launching smoke test (${TimeoutSeconds}s timeout)..." -ForegroundColor Green

    # 2. BOOT (with timeout)
    $bootRes = Invoke-CmdCaptured -Command $RunCommand -OutFile $bootOut -ErrFile $bootErr -Cwd $workFull -TimeoutSec $TimeoutSeconds

    if (-not $bootRes.Exited) {
        Save-Checkpoint -Iter $i -Status "BOOT_TIMEOUT_ALIVE"
        $statePath = Write-State @{
            iteration      = $i
            status         = "BOOT_TIMEOUT_ALIVE"
            next_action    = "VISUAL_VERIFY"
            timeout_sec    = $TimeoutSeconds
            boot_out_log   = $bootOut
            boot_err_log   = $bootErr
            stdout_tail    = (Get-TailLines $bootOut 30)
            stderr_tail    = (Get-TailLines $bootErr 30)
        }
        Write-Host "BOOT STAYED ALIVE for ${TimeoutSeconds}s! Ready for visual check. State: $statePath" -ForegroundColor Green
        exit 0
    }

    $bootExit = $bootRes.ExitCode
    if ($bootExit -eq 0) {
        Save-Checkpoint -Iter $i -Status "BOOT_EXITED_CLEAN"
        $statePath = Write-State @{
            iteration    = $i
            status       = "BOOT_EXITED_CLEAN"
            next_action  = "VERIFY_RESULT"
            boot_exit    = $bootExit
            boot_out_log = $bootOut
            boot_err_log = $bootErr
            stdout_tail  = (Get-TailLines $bootOut 30)
            stderr_tail  = (Get-TailLines $bootErr 30)
        }
        Write-Host "BOOT EXITED CLEAN (code 0). State: $statePath" -ForegroundColor Green
        exit 0
    }

    # Crashed on boot
    $statePath = Write-State @{
        iteration    = $i
        status       = "BOOT_CRASHED"
        next_action  = "FIX_CRASH_OR_STUB"
        boot_exit    = $bootExit
        boot_out_log = $bootOut
        boot_err_log = $bootErr
        stdout_tail  = (Get-TailLines $bootOut 30)
        stderr_tail  = (Get-TailLines $bootErr 40)
    }
    Write-Host "BOOT CRASHED (exit $bootExit). State: $statePath" -ForegroundColor Red

    if ($PatchCommand -and $i -lt $MaxIterations) {
        $env:RR_STATE_JSON = $statePath
        Write-Host "Running PatchCommand hook..." -ForegroundColor Cyan
        Push-Location $workFull
        try {
            cmd /c $PatchCommand
            $patchExit = $LASTEXITCODE
        } finally {
            Pop-Location
        }
        if ($patchExit -ne 0) {
            Write-Host "PatchCommand failed (exit $patchExit). Aborting loop." -ForegroundColor Red
            exit 5
        }
        continue
    }
    exit 3
}

$fallbackState = Write-State @{
    iteration     = $MaxIterations
    status        = "FALLBACK_RECOMMENDED"
    next_action   = "OFFER_EMULATOR_FALLBACK"
    fallback_note = "MaxIterations reached without clean boot. See references/recomp/recipes/ for PCSX2/Dolphin/Xenia HD fallback."
}
Write-Host "Reached MaxIterations ($MaxIterations). Fallback recommended. State: $fallbackState" -ForegroundColor Yellow
exit 4
