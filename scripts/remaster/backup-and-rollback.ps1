<#
.SYNOPSIS
    Safe backup and 1-click rollback generator for REMASTER track.
    Copies targeted files (or top-level configs/DLLs) into _backup/ without modifying originals,
    and writes RESTORE_ORIGINAL.bat inside the game directory.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$GameDir,

    [string[]]$IncludePatterns = @('*.ini', '*.cfg', '*.conf', '*.xml', '*.json', 'd3d8.dll', 'd3d9.dll', 'd3d10.dll', 'd3d11.dll', 'dxgi.dll', 'ddraw.dll', 'opengl32.dll')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $GameDir)) {
    Write-Error "GameDir not found: $GameDir"
    exit 1
}

$gameFull = (Resolve-Path -LiteralPath $GameDir).Path
$backupDir = Join-Path $gameFull "_backup"
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$copied = 0
foreach ($pattern in $IncludePatterns) {
    $matches = @(Get-ChildItem -LiteralPath $gameFull -Filter $pattern -File -ErrorAction SilentlyContinue)
    foreach ($file in $matches) {
        $dst = Join-Path $backupDir $file.Name
        if (-not (Test-Path -LiteralPath $dst)) {
            Copy-Item -LiteralPath $file.FullName -Destination $dst -Force
            $copied++
        }
    }
}

$restoreBat = Join-Path $gameFull "RESTORE_ORIGINAL.bat"
$batContent = @"
@echo off
setlocal
echo Restoring original files from _backup\ ...
if not exist "%~dp0_backup" (
    echo Error: _backup folder not found.
    pause
    exit /b 1
)
xcopy /E /Y /I "%~dp0_backup\*" "%~dp0" >nul
echo Done. Original backed-up files restored.
pause
"@
Set-Content -LiteralPath $restoreBat -Value $batContent -Encoding ASCII

Write-Host "Backup complete: $copied file(s) copied into $backupDir" -ForegroundColor Green
Write-Host "Rollback script created: $restoreBat" -ForegroundColor Green
