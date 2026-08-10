param()
Add-Type -AssemblyName System.Drawing

$act1Path = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$act2Path = Resolve-Path "assets/backgrounds/act2-clean-plate.png"

$bmpAct1 = [System.Drawing.Bitmap]::FromFile($act1Path)
$bmpAct2 = [System.Drawing.Bitmap]::FromFile($act2Path)

$w = $bmpAct1.Width
$h = $bmpAct1.Height

# Create a clean composite bitmap
$outBmp = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($outBmp)
$g.DrawImage($bmpAct2, 0, 0, $w, $h)
$g.Dispose()

# Define room boundary polygon equation
# Bottom-left line: from (x: 0, y: 560) to (x: 630, y: 768) -> slope = (768 - 560) / 630 = 0.33
# Bottom-right line: from (x: 630, y: 768) to (x: 1376, y: 640) -> slope = (640 - 768) / (1376 - 630) = -0.171
# Top-left wall line: from (x: 0, y: 280) to (x: 430, y: 0)

for ($y = 0; $y -lt $h; $y++) {
    for ($x = 0; $x -lt $w; $x++) {
        # Check if point (x, y) is outside the room floor/wall polygon
        $c1 = $bmpAct1.GetPixel($x, $y)

        # In Act 1, outer void background pixels are very dark void colors (R < 16, G < 18, B < 24)
        # Or check if Y is below the bottom-left / bottom-right floor lines
        $isBottomLeftVoid = ($y -gt (540 + 0.33 * $x))
        $isBottomRightVoid = ($y -gt (768 - 0.17 * ($x - 630))) -and ($x -gt 630)

        # Also check dark void color matching from Act 1
        if ($isBottomLeftVoid -or $isBottomRightVoid -or ($c1.R -lt 15 -and $c1.G -lt 18 -and $c1.B -lt 25 -and ($y -gt 500 -or $x -lt 400))) {
            $outBmp.SetPixel($x, $y, $c1)
        }
    }
}

$bmpAct1.Dispose()
$bmpAct2.Dispose()

$tmp = "$act2Path.tmp.png"
$outBmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$outBmp.Dispose()

Remove-Item $act2Path -Force
Move-Item $tmp $act2Path -Force
Write-Output "Fixed Act 2 bottom-left and bottom-right room geometry bounds!"
