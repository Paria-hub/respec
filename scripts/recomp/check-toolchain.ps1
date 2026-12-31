<#
.SYNOPSIS
    Checks the local Windows PC toolchain required for static recompilation builds
    and optionally installs missing tools via winget when -Install is passed.
#>
[CmdletBinding()]
param(
    [switch]$Install
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$checks = @(
    @{ Name = 'git';    Cmd = 'git';    WingetId = 'Git.Git';                  Purpose = 'Clone recomp repos & checkpoints' },
    @{ Name = 'cmake';  Cmd = 'cmake';  WingetId = 'Kitware.CMake';            Purpose = 'Configure C/C++ recomp builds' },
    @{ Name = 'ninja';  Cmd = 'ninja';  WingetId = 'Ninja-build.Ninja';        Purpose = 'Fast C/C++ build runner' },
    @{ Name = 'clang';  Cmd = 'clang';  WingetId = 'LLVM.LLVM';                Purpose = 'C/C++ compiler for recomp' },
    @{ Name = 'python'; Cmd = 'python'; WingetId = 'Python.Python.3.12';       Purpose = 'oracle-diff, frame-check, splat, m2c' },
    @{ Name = 'cargo';  Cmd = 'cargo';  WingetId = 'Rustlang.Rustup';          Purpose = 'Rust recomps (e.g., GameCubeRecompiled)' }
)

$missing = @()
Write-Host "=== RECOMP TOOLCHAIN CHECK (WINDOWS) ===" -ForegroundColor Cyan
foreach ($c in $checks) {
    $found = [bool](Get-Command $c.Cmd -ErrorAction SilentlyContinue)
    $status = if ($found) { "OK" } else { "MISSING" }
    $color = if ($found) { "Green" } else { "Yellow" }
    Write-Host ("  {0,-8} {1,-8} - {2}" -f $c.Name, $status, $c.Purpose) -ForegroundColor $color
    if (-not $found) { $missing += $c }
}

if ($missing.Count -eq 0) {
    Write-Host "`nAll core recomp tools are installed." -ForegroundColor Green
    exit 0
}

$hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)
Write-Host "`nMissing $($missing.Count) tool(s). winget available: $hasWinget" -ForegroundColor Cyan

if (-not $Install) {
    Write-Host "Run with -Install to install via winget, or run manually:" -ForegroundColor Cyan
    foreach ($m in $missing) {
        Write-Host "  winget install --id $($m.WingetId) -e"
    }
    exit 2
}

if (-not $hasWinget) {
    Write-Error "winget is not available on this PC."
    exit 1
}

foreach ($m in $missing) {
    Write-Host "`nInstalling $($m.Name) ($($m.WingetId))..." -ForegroundColor Cyan
    & winget install --id $m.WingetId -e --accept-package-agreements --accept-source-agreements
}
Write-Host "`nDone. Open a new terminal so updated PATH entries take effect." -ForegroundColor Green
