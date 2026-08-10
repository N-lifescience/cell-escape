param()
Add-Type -AssemblyName System.Drawing

$cleanPath = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$gatePath = Resolve-Path "assets/backgrounds/act1-membrane-gate.png"

$bmpClean = [System.Drawing.Bitmap]::FromFile($cleanPath)
$bmpGate = [System.Drawing.Bitmap]::FromFile($gatePath)

# Find best alignment offset (dx, dy) in range [-30..30] matching the floor grid lines near (x: 1000, y: 650)
$bestDx = 0; $bestDy = 0; $minDiff = [double]::MaxValue

for ($dy = -20; $dy -le 20; $dy += 2) {
    for ($dx = -20; $dx -le 20; $dx += 2) {
        $diff = 0
        $count = 0
        for ($y = 600; $y -lt 680; $y += 4) {
            for ($x = 1000; $x -lt 1150; $x += 4) {
                $gx = $x + $dx
                $gy = $y + $dy
                if ($gx -ge 0 -and $gx -lt $bmpGate.Width -and $gy -ge 0 -and $gy -lt $bmpGate.Height) {
                    $c1 = $bmpClean.GetPixel($x, $y)
                    $c2 = $bmpGate.GetPixel($gx, $gy)
                    $diff += [Math]::Abs($c1.R - $c2.R) + [Math]::Abs($c1.G - $c2.G) + [Math]::Abs($c1.B - $c2.B)
                    $count++
                }
            }
        }
        if ($count -gt 0) {
            $avgDiff = $diff / $count
            if ($avgDiff -lt $minDiff) {
                $minDiff = $avgDiff
                $bestDx = $dx
                $bestDy = $dy
            }
        }
    }
}

Write-Output "Best offset: dx=$bestDx, dy=$bestDy (avg diff: $minDiff)"

# Now copy the bottom-right corner with bestDx, bestDy
$w = $bmpClean.Width
$h = $bmpClean.Height
$startX = [int]($w * 0.82)
$startY = [int]($h * 0.78)

for ($y = $startY; $y -lt $h; $y++) {
    for ($x = $startX; $x -lt $w; $x++) {
        $gx = $x + $bestDx
        $gy = $y + $bestDy
        if ($gx -ge 0 -and $gx -lt $bmpGate.Width -and $gy -ge 0 -and $gy -lt $bmpGate.Height) {
            $cg = $bmpGate.GetPixel($gx, $gy)
            $bmpClean.SetPixel($x, $y, $cg)
        }
    }
}

$bmpGate.Dispose()
$tmp = "$cleanPath.tmp.png"
$bmpClean.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmpClean.Dispose()

Remove-Item $cleanPath -Force
Move-Item $tmp $cleanPath -Force
Write-Output "Perfect alignment patch completed!"
