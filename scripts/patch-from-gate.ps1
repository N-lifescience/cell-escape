param()
Add-Type -AssemblyName System.Drawing

$cleanPath = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$gatePath = Resolve-Path "assets/backgrounds/act1-membrane-gate.png"

$bmpClean = [System.Drawing.Bitmap]::FromFile($cleanPath)
$bmpGate = [System.Drawing.Bitmap]::FromFile($gatePath)

# Resize gate image to match clean plate width & height if needed
$canvas = New-Object System.Drawing.Bitmap($bmpClean.Width, $bmpClean.Height)
$g = [System.Drawing.Graphics]::FromImage($canvas)
$g.DrawImage($bmpClean, 0, 0, $bmpClean.Width, $bmpClean.Height)

# Copy bottom right patch (x: 0.88*w..w-1, y: 0.82*h..h-1)
$startX = [int]($canvas.Width * 0.88)
$startY = [int]($canvas.Height * 0.82)

$scaleX = $bmpGate.Width / $canvas.Width
$scaleY = $bmpGate.Height / $canvas.Height

for ($y = $startY; $y -lt $canvas.Height; $y++) {
    for ($x = $startX; $x -lt $canvas.Width; $x++) {
        $gx = [Math]::Min($bmpGate.Width - 1, [int]($x * $scaleX))
        $gy = [Math]::Min($bmpGate.Height - 1, [int]($y * $scaleY))
        $cg = $bmpGate.GetPixel($gx, $gy)
        $canvas.SetPixel($x, $y, $cg)
    }
}

$g.Dispose()
$bmpClean.Dispose()
$bmpGate.Dispose()

$tmp = "$cleanPath.tmp.png"
$canvas.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$canvas.Dispose()

Remove-Item $cleanPath -Force
Move-Item $tmp $cleanPath -Force
Write-Output "Successfully patched act1-clean-plate.png bottom-right corner"
