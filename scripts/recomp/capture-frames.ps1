<#
.SYNOPSIS
    Captures screenshots at fixed intervals (default: 5s, 10s, 15s) on Windows
    for visual boot verification with scripts/recomp/frame-check.py.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$OutDir,

    [int[]]$AtSeconds = @(5, 10, 15),
    [switch]$RunCheck
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds

$sorted = @($AtSeconds | Sort-Object)
$elapsed = 0
$captured = @()

foreach ($t in $sorted) {
    $wait = $t - $elapsed
    if ($wait -gt 0) {
        Start-Sleep -Seconds $wait
        $elapsed = $t
    }
    $outPath = Join-Path $OutDir ("frame_{0}s.png" -f $t)
    $bmp = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
    $gfx = [System.Drawing.Graphics]::FromImage($bmp)
    try {
        $gfx.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
        $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $gfx.Dispose()
        $bmp.Dispose()
    }
    Write-Host "Captured: $outPath" -ForegroundColor Green
    $captured += $outPath
}

if ($RunCheck) {
    $checker = Join-Path $PSScriptRoot "frame-check.py"
    if (Test-Path -LiteralPath $checker) {
        & python $checker @captured
        exit $LASTEXITCODE
    }
}
