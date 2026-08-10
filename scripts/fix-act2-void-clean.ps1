param()
Add-Type -AssemblyName System.Drawing

$raw2Path = "C:\Users\User\.gemini\antigravity-cli\brain\459e64f4-7c3e-47d8-8cee-51bc0bcf2ac5\act2_clean_plate_v2_raw_1786277704877.jpg"
$outPath = Resolve-Path "assets/backgrounds/act2-clean-plate.png"

$w = 1376
$h = 768

# Create 1376x768 base from raw2 (Act 2 image)
$rawImg2 = [System.Drawing.Image]::FromFile($raw2Path)
$bmpAct2 = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($bmpAct2)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($rawImg2, 0, 0, $w, $h)
$g.Dispose()
$rawImg2.Dispose()

# Dark void background color matching act1 outer void (#0a0d16)
$voidColor = [System.Drawing.Color]::FromArgb(255, 10, 13, 22)

# Floor diamond boundary equations:
# Bottom-left floor edge: from (x: 0, y: 550) to (x: 688, y: 768) -> slope = (768 - 550) / 688 = 0.31686
# Bottom-right floor edge: from (x: 688, y: 768) to (x: 1376, y: 630) -> slope = (630 - 768) / (1376 - 688) = -0.20058
# Top-left wall edge: from (x: 0, y: 280) to (x: 430, y: 0) -> slope = -280 / 430 = -0.65116

for ($y = 0; $y -lt $h; $y++) {
    for ($x = 0; $x -lt $w; $x++) {
        $isBottomLeftVoid = ($y -gt (550 + 0.31686 * $x)) -and ($x -le 688)
        $isBottomRightVoid = ($y -gt (768 - 0.20058 * ($x - 688))) -and ($x -gt 688)
        $isTopLeftVoid = ($y -lt (280 - 0.65116 * $x)) -and ($x -lt 430)

        if ($isBottomLeftVoid -or $isBottomRightVoid -or $isTopLeftVoid) {
            $bmpAct2.SetPixel($x, $y, $voidColor)
        }
    }
}

$tmp = "$outPath.tmp.png"
$bmpAct2.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmpAct2.Dispose()

Remove-Item $outPath -Force
Move-Item $tmp $outPath -Force
Write-Output "Cleaned outer void background of act2-clean-plate.png with sharp isometric room edges!"
