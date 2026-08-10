Add-Type -AssemblyName System.Drawing
$files = Get-ChildItem "C:\Users\User\.gemini\antigravity-cli\brain\459e64f4-7c3e-47d8-8cee-51bc0bcf2ac5\act2_clean_plate*"
foreach ($f in $files) {
    $bmp = [System.Drawing.Bitmap]::FromFile($f.FullName)
    Write-Host "$($f.Name) -> $($bmp.Width)x$($bmp.Height)"
    $bmp.Dispose()
}
