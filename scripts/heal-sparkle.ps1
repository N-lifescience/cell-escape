param(
    [string]$Path = "assets/backgrounds/act1-clean-plate.png"
)
Add-Type -AssemblyName System.Drawing

# Re-read original raw or clean act1 image if backup exists, or let's heal the patch region
$resolved = Resolve-Path $Path
$bmp = [System.Drawing.Bitmap]::FromFile($resolved)
$w = $bmp.Width
$h = $bmp.Height

# Heal the 100x100 corner region at bottom right (x: 1230..1376, y: 650..768)
# We sample colors row by row from x = 1180..1220 for each y
for ($y = [int]($h * 0.82); $y -lt $h; $y++) {
    # Sample a clean pixel color at x = 1180
    $sampleColor = $bmp.GetPixel(1180, $y)
    for ($x = [int]($w * 0.86); $x -lt $w; $x++) {
        $bmp.SetPixel($x, $y, $sampleColor)
    }
}

$tmp = "$resolved.tmp.png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Remove-Item $resolved -Force
Move-Item $tmp $resolved -Force
Write-Output "Healed act1-clean-plate.png bottom-right corner"
