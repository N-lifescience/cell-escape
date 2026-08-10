param(
    [string]$Src = "C:\Users\User\.gemini\antigravity-cli\brain\459e64f4-7c3e-47d8-8cee-51bc0bcf2ac5\.tempmediaStorage\media_1786280537385.png",
    [string]$OutName = "act2-clean-plate-v2.png"
)
Add-Type -AssemblyName System.Drawing

$outPath = Join-Path (Get-Location).Path "assets\backgrounds\$OutName"
$img = [System.Drawing.Image]::FromFile($Src)
$bmp = New-Object System.Drawing.Bitmap(1376, 768)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.DrawImage($img, 0, 0, 1376, 768)
$g.Dispose()
$img.Dispose()

$fs = [System.IO.File]::Create($outPath)
$bmp.Save($fs, [System.Drawing.Imaging.ImageFormat]::Png)
$fs.Dispose()
$bmp.Dispose()

Write-Host "Successfully created clean plate background: $outPath (1376x768)"
