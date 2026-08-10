param(
    [string]$Path = "assets/backgrounds/act1-clean-plate.png"
)
Add-Type -AssemblyName System.Drawing
$resolved = Resolve-Path $Path
$bmp = [System.Drawing.Bitmap]::FromFile($resolved)

$w = $bmp.Width
$h = $bmp.Height

# Clone a clean floor patch from x: 0.70*w..0.80*w, y: 0.85*h..0.95*h over the sparkle area (x: 0.86*w..0.95*w, y: 0.84*h..0.96*h)
$srcX = [int]($w * 0.75)
$srcY = [int]($h * 0.84)
$dstX = [int]($w * 0.88)
$dstY = [int]($h * 0.84)
$pw = [int]($w * 0.10)
$ph = [int]($h * 0.12)

$g = [System.Drawing.Graphics]::FromImage($bmp)
$srcRect = New-Object System.Drawing.Rectangle($srcX, $srcY, $pw, $ph)
$dstRect = New-Object System.Drawing.Rectangle($dstX, $dstY, $pw, $ph)
$g.DrawImage($bmp, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
$g.Dispose()

$tmp = "$resolved.tmp.png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Remove-Item $resolved -Force
Move-Item $tmp $resolved -Force
Write-Output "Patched sparkle watermark seamlessly on $Path"
