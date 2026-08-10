param(
    [Parameter(Mandatory=$true)][string]$Path
)
Add-Type -AssemblyName System.Drawing
$resolved = Resolve-Path $Path
$bmp = [System.Drawing.Bitmap]::FromFile($resolved)
$bmp.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX)
$tmp = "$resolved.tmp.png"
$bmp.Save($tmp, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Remove-Item $resolved -Force
Move-Item $tmp $resolved -Force
Write-Output "Flipped $Path"
