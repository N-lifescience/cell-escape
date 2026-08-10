param()
Add-Type -AssemblyName System.Drawing

$srcPath = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$outPath = "assets/backgrounds/act1-clean-plate-v2.png"

$bmp = [System.Drawing.Bitmap]::FromFile($srcPath)
$w = $bmp.Width
$h = $bmp.Height

$outBmp = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($outBmp)
$g.DrawImage($bmp, 0, 0, $w, $h)
$g.Dispose()

# Exact Star Bounding Box: X=[2466 .. 2559], Y=[1248 .. 1341]
for ($y = 1240; $y -le 1350; $y++) {
    for ($x = 2460; $x -le 2565; $x++) {
        $c = $bmp.GetPixel($x, $y)
        # Target star pixels
        if ($c.R -gt 65 -and $c.G -gt 65 -and $c.B -gt 70) {
            # Offset -80px to left (clean floor tile texture)
            $refC = $bmp.GetPixel($x - 80, $y)
            $outBmp.SetPixel($x, $y, $refC)
        }
    }
}

$bmp.Dispose()
$outBmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$outBmp.Dispose()
Write-Output "Spotless pixel-perfect sparkle removal saved to act1-clean-plate-v2.png!"
