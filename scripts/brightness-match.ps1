param()
Add-Type -AssemblyName System.Drawing

$cleanPath = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$bmp = [System.Drawing.Bitmap]::FromFile($cleanPath)
$w = $bmp.Width
$h = $bmp.Height

$startX = [int]($w * 0.82)
$startY = [int]($h * 0.78)

# Feather the border pixels along startX and startY (width 16px)
for ($y = $startY - 16; $y -lt $h; $y++) {
    for ($x = $startX - 16; $x -lt $w; $x++) {
        if ($x -ge 0 -and $y -ge 0 -and $x -lt $w -and $y -lt $h) {
            # Compute distance factor from border
            $distX = [Math]::Max(0, $startX - $x)
            $distY = [Math]::Max(0, $startY - $y)
            $dist = [Math]::Max($distX, $distY)
            if ($dist -gt 0 -and $dist -le 16) {
                $alpha = (16 - $dist) / 16.0
                $c = $bmp.GetPixel($x, $y)
                $neighborC = $bmp.GetPixel([Math]::Max(0, $startX - 20), $y)
                $blendR = [int]($c.R * $alpha + $neighborC.R * (1 - $alpha))
                $blendG = [int]($c.G * $alpha + $neighborC.G * (1 - $alpha))
                $blendB = [int]($c.B * $alpha + $neighborC.B * (1 - $alpha))
                $bmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(255, $blendR, $blendG, $blendB))
            }
        }
    }
}

$tmp = "$cleanPath.tmp.png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

Remove-Item $cleanPath -Force
Move-Item $tmp $cleanPath -Force
Write-Output "Feathered patch border seamlessly"
