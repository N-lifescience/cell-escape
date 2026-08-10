param()
Add-Type -AssemblyName System.Drawing

$srcPath = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$bmp = [System.Drawing.Bitmap]::FromFile($srcPath)
$w = $bmp.Width
$h = $bmp.Height

$minX = $w; $maxX = 0; $minY = $h; $maxY = 0

for ($y = 1100; $y -lt $h; $y++) {
    for ($x = 2300; $x -lt $w; $x++) {
        $c = $bmp.GetPixel($x, $y)
        if ($c.R -gt 130 -and $c.G -gt 130 -and $c.B -gt 130) {
            if ($x -lt $minX) { $minX = $x }
            if ($x -gt $maxX) { $maxX = $x }
            if ($y -lt $minY) { $minY = $y }
            if ($y -gt $maxY) { $maxY = $y }
        }
    }
}
$bmp.Dispose()

Write-Output "Image Resolution: $w x $h"
Write-Output "Exact Star Bounding Box: X=[$minX .. $maxX], Y=[$minY .. $maxY]"
