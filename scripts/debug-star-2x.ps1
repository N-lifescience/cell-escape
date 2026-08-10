param()
Add-Type -AssemblyName System.Drawing

$srcPath = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$bmp = [System.Drawing.Bitmap]::FromFile($srcPath)

$minX = 3000; $maxX = 0; $minY = 3000; $maxY = 0

for ($y = 1100; $y -lt $bmp.Height; $y++) {
    for ($x = 2300; $x -lt $bmp.Width; $x++) {
        $c = $bmp.GetPixel($x, $y)
        # Sparkle star pixels are noticeably brighter than dark floor background (R > 80 && G > 80 && B > 85)
        if ($c.R -gt 80 -and $c.G -gt 80 -and $c.B -gt 85) {
            if ($x -lt $minX) { $minX = $x }
            if ($x -gt $maxX) { $maxX = $x }
            if ($y -lt $minY) { $minY = $y }
            if ($y -gt $maxY) { $maxY = $y }
        }
    }
}
$bmp.Dispose()

Write-Output "DEBUG STAR BOUNDS: X=[$minX .. $maxX], Y=[$minY .. $maxY]"
