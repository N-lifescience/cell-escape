param()
Add-Type -AssemblyName System.Drawing

$act1Path = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$raw2Path = "C:\Users\User\.gemini\antigravity-cli\brain\459e64f4-7c3e-47d8-8cee-51bc0bcf2ac5\act2_clean_plate_v2_raw_1786277704877.jpg"
$outPath = Resolve-Path "assets/backgrounds/act2-clean-plate.png"

$bmpAct1 = [System.Drawing.Bitmap]::FromFile($act1Path)
$rawImg2 = [System.Drawing.Image]::FromFile($raw2Path)

$w = 1376
$h = 768

# Create 1376x768 base from raw2 (Act 2 image)
$bmpAct2 = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($bmpAct2)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($rawImg2, 0, 0, $w, $h)
$g.Dispose()
$rawImg2.Dispose()

# Create clean composite bitmap
$outBmp = New-Object System.Drawing.Bitmap($w, $h)
$gOut = [System.Drawing.Graphics]::FromImage($outBmp)
$gOut.DrawImage($bmpAct2, 0, 0, $w, $h)
$gOut.Dispose()

# Outer void bounds equations:
# Bottom-left void: y > 560 + (768 - 560) / 630 * x
# Bottom-right void: y > 768 - (768 - 630) / (1376 - 630) * (x - 630)
# Top-left void: y < 280 - (280 / 430) * x

for ($y = 0; $y -lt $h; $y++) {
    for ($x = 0; $x -lt $w; $x++) {
        $c1 = $bmpAct1.GetPixel($x, $y)
        
        # Exact outer void mask test: only replace pixels outside the isometric room walls
        $isBottomLeftVoid = ($y -gt (555 + 0.33 * $x)) -and ($x -lt 630)
        $isBottomRightVoid = ($y -gt (768 - 0.18 * ($x - 630))) -and ($x -ge 630)
        $isTopLeftVoid = ($y -lt (270 - 0.65 * $x)) -and ($x -lt 410)
        
        if ($isBottomLeftVoid -or $isBottomRightVoid -or $isTopLeftVoid) {
            $outBmp.SetPixel($x, $y, $c1)
        }
    }
}

$bmpAct1.Dispose()
$bmpAct2.Dispose()

$tmp = "$outPath.tmp.png"
$outBmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$outBmp.Dispose()

Remove-Item $outPath -Force
Move-Item $tmp $outPath -Force
Write-Output "Cleanly masked outer void background bounds on Act 2 plate!"
