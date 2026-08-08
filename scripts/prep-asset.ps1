param(
    [Parameter(Mandatory=$true)][string]$Src,
    [Parameter(Mandatory=$true)][string]$Out
)
Add-Type -AssemblyName System.Drawing

$resolvedSrc = Resolve-Path $Src
$bmp = [System.Drawing.Bitmap]::FromFile($resolvedSrc)

$code = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;

public class FastChroma {
    public static Bitmap Process(Bitmap bmp) {
        Bitmap rectBmp = new Bitmap(bmp.Width, bmp.Height, PixelFormat.Format32bppArgb);
        using (Graphics g = Graphics.FromImage(rectBmp)) {
            g.DrawImage(bmp, 0, 0, bmp.Width, bmp.Height);
        }
        BitmapData data = rectBmp.LockBits(new Rectangle(0, 0, rectBmp.Width, rectBmp.Height), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        int bytes = Math.Abs(data.Stride) * rectBmp.Height;
        byte[] rgbValues = new byte[bytes];
        System.Runtime.InteropServices.Marshal.Copy(data.Scan0, rgbValues, 0, bytes);

        int minX = rectBmp.Width, minY = rectBmp.Height, maxX = -1, maxY = -1;

        for (int y = 0; y < rectBmp.Height; y++) {
            int rowStart = y * data.Stride;
            for (int x = 0; x < rectBmp.Width; x++) {
                int idx = rowStart + (x * 4);
                byte b = rgbValues[idx];
                byte g = rgbValues[idx + 1];
                byte r = rgbValues[idx + 2];
                byte a = rgbValues[idx + 3];

                if (r > 140 && b > 140 && g < (Math.Min(r, b) - 40)) {
                    rgbValues[idx + 3] = 0;
                } else if (rgbValues[idx + 3] > 15) {
                    if (x < minX) minX = x;
                    if (y < minY) minY = y;
                    if (x > maxX) maxX = x;
                    if (y > maxY) maxY = y;
                }
            }
        }
        System.Runtime.InteropServices.Marshal.Copy(rgbValues, 0, data.Scan0, bytes);
        rectBmp.UnlockBits(data);

        if (maxX < 0) return null;
        int pad = 3;
        minX = Math.Max(0, minX - pad);
        minY = Math.Max(0, minY - pad);
        maxX = Math.Min(rectBmp.Width - 1, maxX + pad);
        maxY = Math.Min(rectBmp.Height - 1, maxY + pad);
        Rectangle cropRect = new Rectangle(minX, minY, (maxX - minX + 1), (maxY - minY + 1));
        Bitmap trimmed = rectBmp.Clone(cropRect, PixelFormat.Format32bppArgb);
        rectBmp.Dispose();
        return trimmed;
    }
}
"@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
$trimmed = [FastChroma]::Process($bmp)

if ($null -eq $trimmed) {
    Write-Output "EMPTY: fully transparent image, nothing to crop"
    $bmp.Dispose()
    exit 1
}

New-Item -ItemType Directory -Force -Path (Split-Path $Out) | Out-Null
$trimmed.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Output "$($trimmed.Width) x $($trimmed.Height) -> $Out"
$trimmed.Dispose()
$bmp.Dispose()

