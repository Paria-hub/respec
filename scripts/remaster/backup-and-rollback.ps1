<#
.SYNOPSIS
    Safe backup and 1-click rollback generator for REMASTER track.
    Copies targeted files into _backup/ without modifying originals, saves a pre-mod
    manifest so newly added wrapper DLLs/configs can be removed during rollback,
    and writes RESTORE_ORIGINAL.bat inside the game directory.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$GameDir,

    [string[]]$IncludePatterns = @('*.ini', '*.cfg', '*.conf', '*.xml', '*.json', 'd3d8.dll', 'd3d9.dll', 'd3d10.dll', 'd3d11.dll', 'd3d12.dll', 'dxgi.dll', 'ddraw.dll', 'opengl32.dll', 'dinput8.dll', 'winmm.dll', 'version.dll')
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

# Record pre-mod top-level file manifest once (never overwrite on re-runs)
$manifestPath = Join-Path $backupDir "premod_manifest.txt"
if (-not (Test-Path -LiteralPath $manifestPath)) {
    $existingNames = @(Get-ChildItem -LiteralPath $gameFull -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notin @('RESTORE_ORIGINAL.bat', 'RESTORE_ORIGINAL.sh') } |
        ForEach-Object { $_.Name } | Sort-Object -Unique)
    Set-Content -LiteralPath $manifestPath -Value $existingNames -Encoding ASCII
}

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
setlocal EnableExtensions
echo Restoring original files from _backup\ ...
if not exist "%~dp0_backup" (
    echo Error: _backup folder not found.
    pause
    exit /b 1
)
for %%F in (d3d8.dll d3d9.dll d3d10.dll d3d11.dll d3d12.dll dxgi.dll ddraw.dll opengl32.dll dinput8.dll winmm.dll version.dll reshade.ini dxvk.conf dgvoodoo.conf specialk.ini rtx.conf) do (
    if exist "%~dp0%%F" (
        findstr /I /X /C:"%%F" "%~dp0_backup\premod_manifest.txt" >nul 2>&1
        if errorlevel 1 (
            del /F /Q "%~dp0%%F" >nul 2>&1
            echo Removed added wrapper: %%F
        )
    )
)
for /F "delims=" %%F in ('dir /B /A-D "%~dp0_backup" 2^>nul') do (
    if /I not "%%F"=="premod_manifest.txt" (
        copy /Y "%~dp0_backup\%%F" "%~dp0%%F" >nul
    )
)
echo Done. Original files restored and added wrappers removed.
pause
"@
Set-Content -LiteralPath $restoreBat -Value $batContent -Encoding ASCII

Write-Host "Backup complete: $copied file(s) copied into $backupDir" -ForegroundColor Green
Write-Host "Pre-mod manifest: $manifestPath" -ForegroundColor Green
Write-Host "Rollback script created: $restoreBat" -ForegroundColor Green
Write-Host "Note: Only top-level files/wrappers are backed up automatically. Back up modified subfolder files manually." -ForegroundColor Yellow
