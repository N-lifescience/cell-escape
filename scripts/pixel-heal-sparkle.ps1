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

# Sparkle star region: x: 1225..1275, y: 640..690
for ($y = 635; $y -le 695; $y++) {
    for ($x = 1220; $x -le 1280; $x++) {
        $c = $bmp.GetPixel($x, $y)
        # Sparkle star pixels condition
        if ($c.R -gt 55 -and $c.G -gt 60 -and $c.B -gt 75) {
            $sumR = 0; $sumG = 0; $sumB = 0; $count = 0
            for ($dy = -20; $dy -le 20; $dy++) {
                for ($dx = -20; $dx -le 20; $dx++) {
                    $nx = $x + $dx
                    $ny = $y + $dy
                    if ($nx -ge 0 -and $nx -lt $w -and $ny -ge 0 -and $ny -lt $h) {
                        if ($nx -lt 1215 -or $nx -gt 1285 -or $ny -lt 630 -or $ny -gt 700) {
                            $nc = $bmp.GetPixel($nx, $ny)
                            $dist = [Math]::Sqrt($dx*$dx + $dy*$dy)
                            $weight = 1.0 / ($dist * $dist)
                            $sumR += $nc.R * $weight
                            $sumG += $nc.G * $weight
                            $sumB += $nc.B * $weight
                            $count += $weight
                        }
                    }
                }
            }
            if ($count -gt 0) {
                $avgR = [int]($sumR / $count)
                $avgG = [int]($sumG / $count)
                $avgB = [int]($sumB / $count)
                $outBmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($c.A, $avgR, $avgG, $avgB))
            }
        }
    }
}

$bmp.Dispose()
$outBmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$outBmp.Dispose()
Write-Output "Spotless pixel-level sparkle removal saved to act1-clean-plate-v2.png"
