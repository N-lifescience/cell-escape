param()
Add-Type -AssemblyName System.Drawing

$srcPath = Resolve-Path "assets/backgrounds/act1-clean-plate.png"
$bmp = [System.Drawing.Bitmap]::FromFile($srcPath)
$w = $bmp.Width
$h = $bmp.Height

for ($y = 600; $y -lt 740; $y++) {
    for ($x = 1150; $x -lt 1370; $x++) {
        $c = $bmp.GetPixel($x, $y)
        # Find pure white or light grey star center
        if ($c.R -gt 150 -and $c.G -gt 150 -and $c.B -gt 150) {
            Write-Output "Found star pixel at x=$x, y=$y (RGB: $($c.R),$($c.G),$($c.B))"
        }
    }
}
$bmp.Dispose()
