<#
.SYNOPSIS
    Selects a small, varied pilot batch of textures (default: 15) for AI upscaling verification
    before running chaiNNer or Upscayl on thousands of game textures.
    Prefixes copied names with a zero-padded index so duplicate filenames across subfolders never collide.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$TexturesDir,

    [string]$OutDir = "",
    [int]$Count = 15
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $TexturesDir)) {
    Write-Error "TexturesDir not found: $TexturesDir"
    exit 1
}

$srcFull = (Resolve-Path -LiteralPath $TexturesDir).Path
if (-not $OutDir) {
    $OutDir = Join-Path $srcFull "_pilot_batch"
}
$outFull = [System.IO.Path]::GetFullPath($OutDir)
New-Item -ItemType Directory -Path $outFull -Force | Out-Null

$exts = @('.png', '.dds', '.tga', '.bmp', '.jpg', '.jpeg', '.webp')
$all = @(Get-ChildItem -LiteralPath $srcFull -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $exts -contains $_.Extension.ToLowerInvariant() -and $_.FullName -notlike "$outFull*" } |
    Sort-Object Length, FullName)

if ($all.Count -eq 0) {
    Write-Host "No texture images found in: $srcFull" -ForegroundColor Yellow
    exit 1
}

# Spread selection evenly across file sizes (small UI/icons -> large environment textures)
$take = [Math]::Min($Count, $all.Count)
$selected = @()
if ($take -eq 1) {
    $selected = @($all[0])
} else {
    for ($i = 0; $i -lt $take; $i++) {
        $idx = [int][Math]::Floor(($i * ($all.Count - 1)) / ($take - 1))
        $selected += $all[$idx]
    }
}

$pad = [Math]::Max(2, ($selected.Count.ToString()).Length)
for ($i = 0; $i -lt $selected.Count; $i++) {
    $f = $selected[$i]
    $prefix = ($i + 1).ToString("D$pad")
    $dst = Join-Path $outFull ("{0}_{1}" -f $prefix, $f.Name)
    Copy-Item -LiteralPath $f.FullName -Destination $dst -Force
}

Write-Host "Pilot batch ready: $($selected.Count) texture(s) copied from $($all.Count) total." -ForegroundColor Green
Write-Host "Output folder: $outFull" -ForegroundColor Green
Write-Host "Next: upscale this small folder in chaiNNer/Upscayl, check alpha/text/mipmaps in-game, then process all." -ForegroundColor Cyan
