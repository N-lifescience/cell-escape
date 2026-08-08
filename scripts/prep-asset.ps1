param(
    [Parameter(Mandatory=$true)][string]$Src,
    [Parameter(Mandatory=$true)][string]$Out
)
# Single-image version of chroma-key-and-crop.ps1 / crop-sprites.ps1: key out
# magenta background (if present), trim to the opaque bounding box, save, and
# print the final pixel size -- that size is naturalW/naturalH for the
# hotspot/decor entry (see asset-harness.md).
Add-Type -AssemblyName System.Drawing

function Is-Magenta($c) {
    return ($c.R -gt 140) -and ($c.B -gt 140) -and ($c.G -lt ([Math]::Min($c.R, $c.B) - 40))
}

function Trim-Alpha($bmp) {
    $minX = $bmp.Width; $minY = $bmp.Height; $maxX = -1; $maxY = -1
    for ($y = 0; $y -lt $bmp.Height; $y++) {
        for ($x = 0; $x -lt $bmp.Width; $x++) {
            if ($bmp.GetPixel($x, $y).A -gt 15) {
                if ($x -lt $minX) { $minX = $x }
                if ($y -lt $minY) { $minY = $y }
                if ($x -gt $maxX) { $maxX = $x }
                if ($y -gt $maxY) { $maxY = $y }
            }
        }
    }
    if ($maxX -lt 0) { return $null }
    $pad = 3
    $minX = [Math]::Max(0, $minX - $pad)
    $minY = [Math]::Max(0, $minY - $pad)
    $maxX = [Math]::Min($bmp.Width - 1, $maxX + $pad)
    $maxY = [Math]::Min($bmp.Height - 1, $maxY + $pad)
    $rect = New-Object System.Drawing.Rectangle($minX, $minY, ($maxX-$minX+1), ($maxY-$minY+1))
    return $bmp.Clone($rect, $bmp.PixelFormat)
}

$resolvedSrc = Resolve-Path $Src
$bmp = [System.Drawing.Bitmap]::FromFile($resolvedSrc)

for ($y = 0; $y -lt $bmp.Height; $y++) {
    for ($x = 0; $x -lt $bmp.Width; $x++) {
        $c = $bmp.GetPixel($x, $y)
        if (Is-Magenta $c) {
            $bmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0,0,0,0))
        }
    }
}

$trimmed = Trim-Alpha $bmp
if ($null -eq $trimmed) {
    Write-Output "EMPTY: fully transparent image, nothing to crop"
    $bmp.Dispose()
    exit 1
}

New-Item -ItemType Directory -Force -Path (Split-Path $Out) | Out-Null
$trimmed.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Output "$($trimmed.Width) x $($trimmed.Height) -> $Out"
$trimmed.Dispose()
$bmp.Dispose()
