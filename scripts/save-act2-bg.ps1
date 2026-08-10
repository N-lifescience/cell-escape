param()
Add-Type -AssemblyName System.Drawing

$src = "C:\Users\User\.gemini\antigravity-cli\brain\459e64f4-7c3e-47d8-8cee-51bc0bcf2ac5\act2_clean_plate_v2_raw_1786277704877.jpg"
$out = Resolve-Path "assets/backgrounds/act2-clean-plate.png"

$img = [System.Drawing.Image]::FromFile($src)
$bmp = New-Object System.Drawing.Bitmap(1376, 768)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($img, 0, 0, 1376, 768)

# Apply horizontal flip
$bmp.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX)

$g.Dispose()
$img.Dispose()

$tmp = "$out.tmp.png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

Remove-Item $out -Force
Move-Item $tmp $out -Force
Write-Output "Successfully saved new 2막 (Act 2) clean background plate (1376x768, Flipped) to act2-clean-plate.png"
