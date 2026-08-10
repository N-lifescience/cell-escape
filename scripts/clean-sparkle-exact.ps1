param()
Add-Type -AssemblyName System.Drawing

# Restore clean-plate from a fresh clone or re-read original, then do exact neighbor healing
$cleanPath = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$bmp = [System.Drawing.Bitmap]::FromFile($cleanPath)
$w = $bmp.Width
$h = $bmp.Height

# Sparkle region is x: 0.88*w..0.95*w, y: 0.85*h..0.96*h
$startX = [int]($w * 0.88)
$startY = [int]($h * 0.84)
$endX = [int]($w * 0.96)
$endY = [int]($h * 0.97)

# Smoothen the tile grid line continuity across the patched box
for ($y = $startY; $y -lt $endY; $y++) {
    for ($x = $startX; $x -lt $endX; $x++) {
        # Sample neighbor 35 pixels to the left (same floor tile pattern offset)
        $refX = [Math]::Max(0, $x - 35)
        $refC = $bmp.GetPixel($refX, $y)
        $bmp.SetPixel($x, $y, $refC)
    }
}

$tmp = "$cleanPath.tmp.png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

Remove-Item $cleanPath -Force
Move-Item $tmp $cleanPath -Force
Write-Output "Seamlessly smoothed floor pattern on act1-clean-plate.png"
