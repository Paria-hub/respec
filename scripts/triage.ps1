<#
.SYNOPSIS
    Read-only diagnostic script for Remaster & Recomp Agent.
    Detects game file type (ROM/ISO/DOL/ELF/XEX/PC), likely graphics API,
    SHA-256 hash (files <= 512 MB by default), and installed build tools.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [switch]$HashLarge,
    [switch]$Json
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Path)) {
    Write-Error "Path not found: $Path"
    exit 1
}

$targetItem = Get-Item -LiteralPath $Path
$isDir = $targetItem.PSIsContainer

$platformMap = @{
    '.z64' = @{ Platform = 'Nintendo 64 (Big-Endian)'; Method = 'Existing port (Zelda64Recomp/Shipwright/Render96) or N64Recomp + RT64' }
    '.n64' = @{ Platform = 'Nintendo 64 (Little-Endian)'; Method = 'Convert a copy to .z64 then use N64Recomp + RT64' }
    '.v64' = @{ Platform = 'Nintendo 64 (Byte-Swapped)'; Method = 'Convert a copy to .z64 then use N64Recomp + RT64' }
    '.dol' = @{ Platform = 'GameCube / Wii (PowerPC DOL)'; Method = 'gcn-recomp / NWiiRecomp / GameCubeRecompiled / decomp-toolkit' }
    '.elf' = @{ Platform = 'ELF (PS2 / GameCube / Wii / etc.)'; Method = 'PS2Recomp (if PS2 EE) or NWiiRecomp / dtk (if GC/Wii)' }
    '.rvz' = @{ Platform = 'GameCube / Wii (RVZ archive)'; Method = 'Extract .dol/.elf into work/ then use gcn-recomp / NWiiRecomp' }
    '.xex' = @{ Platform = 'Xbox 360 (PowerPC XEX)'; Method = 'Existing port (UnleashedRecomp/HydroThunderPORT) or ReXGlue / XenonRecomp' }
    '.xbe' = @{ Platform = 'Xbox Original (x86 XBE)'; Method = 'xboxrecomp (e.g., etmxb / burnout3 reference)' }
    '.self' = @{ Platform = 'PlayStation SELF (PS3/Vita/PS4/PS5)'; Method = 'ps3recomp / PSRecomp-AutoToolkits / Loom (Route B local build)' }
    '.sprx' = @{ Platform = 'PlayStation PRX/SPRX module (PS3/Vita/PS4)'; Method = 'ps3recomp / PSRecomp-AutoToolkits (NID/LV2 stubs)' }
    '.sfo' = @{ Platform = 'PlayStation PARAM.SFO (PS3/PSP/Vita/PS4)'; Method = 'Inspect TITLE_ID then match ps3recomp / Loom / PSRecomp-AutoToolkits' }
    '.pkg' = @{ Platform = 'PlayStation Package (PS3/Vita/PS4/PS5)'; Method = 'Extract your own legal pkg into work/ then use PSRecomp-AutoToolkits / ps3recomp' }
    '.vpk' = @{ Platform = 'PS Vita Package (ARMv7 VPK)'; Method = 'PSRecomp-AutoToolkits (psvita-autotoolkit)' }
    '.psarc' = @{ Platform = 'PS3/PS4 Archive (PSARC)'; Method = 'Extract into work/ for ps3recomp / Loom / Spindle asset readers' }
    '.chd' = @{ Platform = 'Compressed disc image (PS1/PS2/Dreamcast)'; Method = 'Extract into work/ then use psxrecomp / PS2Recomp or HD emulator' }
    '.cue' = @{ Platform = 'CUE/BIN disc image (PS1/etc.)'; Method = 'psxrecomp (beta) or enhanced emulator (DuckStation + PGXP + HD)' }
    '.bin' = @{ Platform = 'BIN disc image (PS1/PS3 EBOOT.BIN/etc.)'; Method = 'Check if EBOOT.BIN (PS3/PSP: ps3recomp/Loom/PSRecomp-AutoToolkits) or PS1 disc (psxrecomp)' }
    '.iso' = @{ Platform = 'ISO disc image (PS2/PS1/GC/Wii/PC)'; Method = 'Inspect contents (SYSTEM.CNF / ELF / DOL) in work/ to choose PS2Recomp, psxrecomp, or gcn-recomp' }
    '.exe' = @{ Platform = 'PC game (Windows)'; Method = 'PC remaster (dgVoodoo2 / DXVK / RTX Remix / SpecialK / chaiNNer / ReShade)' }
}

$filesToInspect = @()
if ($isDir) {
    $filesToInspect = @(Get-ChildItem -LiteralPath $targetItem.FullName -File -Depth 1 -ErrorAction SilentlyContinue)
} else {
    $filesToInspect = @($targetItem)
}

$hasExeInDir = $isDir -and (@($filesToInspect | Where-Object { $_.Extension.ToLowerInvariant() -eq '.exe' }).Count -gt 0)
$cueBases = @{}
foreach ($item in $filesToInspect) {
    if ($item.Extension.ToLowerInvariant() -eq '.cue') {
        $cueBases[$item.BaseName.ToLowerInvariant()] = $true
    }
}

$detectedGames = @()
foreach ($f in $filesToInspect) {
    $ext = $f.Extension.ToLowerInvariant()
    if ($ext -eq '.bin' -and $isDir) {
        $hasMatchingCue = $cueBases.ContainsKey($f.BaseName.ToLowerInvariant())
        if (-not $hasMatchingCue -and $hasExeInDir) {
            continue
        }
    }
    if ($platformMap.ContainsKey($ext)) {
        $sha = $null
        $sizeMB = [math]::Round($f.Length / 1MB, 2)
        if ($HashLarge -or $f.Length -le 512MB) {
            try {
                $sha = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash
            } catch {
                $sha = "READ_ERROR"
            }
        } else {
            $sha = "SKIPPED (>512 MB, pass -HashLarge)"
        }
        $detectedGames += [PSCustomObject]@{
            File     = $f.Name
            Path     = $f.FullName
            SizeMB   = $sizeMB
            Ext      = $ext
            Platform = $platformMap[$ext].Platform
            Method   = $platformMap[$ext].Method
            SHA256   = $sha
        }
    }
}

# Graphics API & existing wrapper hints for PC folders
$apiHints = @()
if ($isDir) {
    $lowerNames = $filesToInspect | ForEach-Object { $_.Name.ToLowerInvariant() }
    $dllNames = $filesToInspect | Where-Object { $_.Extension.ToLowerInvariant() -eq '.dll' } | ForEach-Object { $_.Name.ToLowerInvariant() }
    foreach ($dll in @('glide.dll','glide2x.dll','glide3x.dll','ddraw.dll','d3d8.dll','d3d9.dll','d3d10.dll','d3d11.dll','d3d12.dll','opengl32.dll','vulkan-1.dll')) {
        if ($dllNames -contains $dll) {
            $apiHints += $dll
        }
    }
    foreach ($mod in @('dxvk.conf','reshade.ini','specialk.ini','dgvoodoo.conf','rtx.conf')) {
        if ($lowerNames -contains $mod) {
            $apiHints += "already present: $mod"
        }
    }
}

# Tools available in PATH
$toolNames = @('git','cmake','ninja','clang','gcc','cl','python','cargo','dotnet','node')
$tools = [ordered]@{}
foreach ($t in $toolNames) {
    $cmd = Get-Command $t -ErrorAction SilentlyContinue
    $tools[$t] = [bool]$cmd
}

$report = [PSCustomObject]@{
    Target        = $targetItem.FullName
    IsDirectory   = $isDir
    DetectedGames = $detectedGames
    ApiHints      = $apiHints
    Tools         = $tools
}

if ($Json) {
    $report | ConvertTo-Json -Depth 5
    exit 0
}

Write-Host "=== REMASTER & RECOMP DIAGNOSTIC (READ-ONLY) ===" -ForegroundColor Cyan
Write-Host "Target: $($report.Target)"
Write-Host ""

if ($detectedGames.Count -eq 0) {
    Write-Host "No known binary/ROM/ISO/EXE detected at root (depth 1)." -ForegroundColor Yellow
} else {
    Write-Host "Detected files:" -ForegroundColor Green
    foreach ($g in $detectedGames) {
        Write-Host "  - $($g.File) ($($g.SizeMB) MB)"
        Write-Host "    Platform: $($g.Platform)"
        Write-Host "    Method  : $($g.Method)"
        Write-Host "    SHA-256 : $($g.SHA256)"
    }
}

if ($apiHints.Count -gt 0) {
    Write-Host ""
    Write-Host "API / Wrapper hints: $($apiHints -join ', ')" -ForegroundColor Green
}

Write-Host ""
Write-Host "Available tools:" -ForegroundColor Cyan
foreach ($k in $tools.Keys) {
    $status = if ($tools[$k]) { "OK" } else { "missing" }
    Write-Host ("  {0,-8} : {1}" -f $k, $status)
}
Write-Host ""
Write-Host "Note: No files were modified." -ForegroundColor DarkGray
