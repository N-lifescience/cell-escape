param()
Add-Type -AssemblyName System.Drawing

$srcPath = "C:\Users\User\.gemini\antigravity-cli\brain\459e64f4-7c3e-47d8-8cee-51bc0bcf2ac5\act2_clean_plate_v2_raw_1786277704877.jpg"
$outPath = Resolve-Path "assets/backgrounds/act2-clean-plate.png"

$img = [System.Drawing.Image]::FromFile($srcPath)
$bmp = New-Object System.Drawing.Bitmap(1376, 768)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($img, 0, 0, 1376, 768)
$g.Dispose()
$img.Dispose()

$tmp = "$outPath.tmp.png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

Remove-Item $outPath -Force
Move-Item $tmp $outPath -Force
Write-Output "Successfully saved un-flipped, clean Act 2 background plate with crisp readable text!"
