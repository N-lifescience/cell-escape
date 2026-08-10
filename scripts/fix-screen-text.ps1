param()
Add-Type -AssemblyName System.Drawing

$srcPath = "C:\Users\User\.gemini\antigravity-cli\brain\459e64f4-7c3e-47d8-8cee-51bc0bcf2ac5\act2_clean_plate_v2_raw_1786277704877.jpg"
$outPath = Resolve-Path "assets/backgrounds/act2-clean-plate.png"

# Start with a fresh 1376x768 flipped base image of v2_raw
$rawImg = [System.Drawing.Image]::FromFile($srcPath)
$baseBmp = New-Object System.Drawing.Bitmap(1376, 768)
$g = [System.Drawing.Graphics]::FromImage($baseBmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($rawImg, 0, 0, 1376, 768)
$rawImg.Dispose()

# Flipped base
$baseBmp.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX)

# Crop ONLY the inner screen monitor content from un-flipped raw image (x: 0.06*w..0.30*w, y: 0.16*h..0.49*h)
$rawImg2 = [System.Drawing.Image]::FromFile($srcPath)
$rawBmp = New-Object System.Drawing.Bitmap(1376, 768)
$g2 = [System.Drawing.Graphics]::FromImage($rawBmp)
$g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g2.DrawImage($rawImg2, 0, 0, 1376, 768)
$g2.Dispose()
$rawImg2.Dispose()

$cropX = [int](1376 * 0.055)
$cropY = [int](768 * 0.17)
$cropW = [int](1376 * 0.25)
$cropH = [int](768 * 0.32)

$screenRect = New-Object System.Drawing.Rectangle($cropX, $cropY, $cropW, $cropH)
$screenCrop = $rawBmp.Clone($screenRect, $rawBmp.PixelFormat)
$rawBmp.Dispose()

# Paste inner screen content onto the right wall monitor of flipped base (dstX: 1376 - cropX - cropW)
$dstX = 1376 - $cropX - $cropW
$dstY = $cropY

$gBase = [System.Drawing.Graphics]::FromImage($baseBmp)
$gBase.DrawImage($screenCrop, $dstX, $dstY, $cropW, $cropH)
$gBase.Dispose()
$screenCrop.Dispose()

$tmp = "$outPath.tmp.png"
$baseBmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$baseBmp.Dispose()

Remove-Item $outPath -Force
Move-Item $tmp $outPath -Force
Write-Output "Perfect inner screen text alignment on act2-clean-plate.png"
