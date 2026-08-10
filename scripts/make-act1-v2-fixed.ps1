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

# Covers full height of star: X: 2440..2580, Y: 1200..1350
for ($y = 1200; $y -le 1350; $y++) {
    for ($x = 2440; $x -le 2580; $x++) {
        $c = $bmp.GetPixel($x, $y)
        # Target star pixels
        if ($c.R -gt 60 -and $c.G -gt 60 -and $c.B -gt 65) {
            $refC = $bmp.GetPixel($x - 100, $y)
            $outBmp.SetPixel($x, $y, $refC)
        }
    }
}

$bmp.Dispose()
$outBmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$outBmp.Dispose()
Write-Output "Spotless pixel-perfect sparkle removal saved to act1-clean-plate-v2.png!"
