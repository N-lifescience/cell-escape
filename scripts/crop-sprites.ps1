Add-Type -AssemblyName System.Drawing

function Trim-Alpha($bmp) {
    $minX = $bmp.Width; $minY = $bmp.Height; $maxX = -1; $maxY = -1
    for ($y = 0; $y -lt $bmp.Height; $y += 2) {
        for ($x = 0; $x -lt $bmp.Width; $x += 2) {
            $a = $bmp.GetPixel($x, $y).A
            if ($a -gt 15) {
                if ($x -lt $minX) { $minX = $x }
                if ($y -lt $minY) { $minY = $y }
                if ($x -gt $maxX) { $maxX = $x }
                if ($y -gt $maxY) { $maxY = $y }
            }
        }
    }
    if ($maxX -lt 0) { return $null }
    $pad = 4
    $minX = [Math]::Max(0, $minX - $pad)
    $minY = [Math]::Max(0, $minY - $pad)
    $maxX = [Math]::Min($bmp.Width - 1, $maxX + $pad)
    $maxY = [Math]::Min($bmp.Height - 1, $maxY + $pad)
    $w = $maxX - $minX + 1
    $h = $maxY - $minY + 1
    $rect = New-Object System.Drawing.Rectangle($minX, $minY, $w, $h)
    return $bmp.Clone($rect, $bmp.PixelFormat)
}

$src = [System.Drawing.Bitmap]::FromFile("C:\Users\User\방탈출\assets\sprites\player-sheet-raw.png")
$cols = 3; $rows = 2
$cw = [Math]::Floor($src.Width / $cols)
$ch = [Math]::Floor($src.Height / $rows)

$names = @("down_walk1","down_walk2","down_idle","up_walk1","up_walk2","right_point")

$i = 0
for ($r = 0; $r -lt $rows; $r++) {
    for ($c = 0; $c -lt $cols; $c++) {
        $rect = New-Object System.Drawing.Rectangle(($c*$cw), ($r*$ch), $cw, $ch)
        $cell = $src.Clone($rect, $src.PixelFormat)
        $trimmed = Trim-Alpha $cell
        if ($null -ne $trimmed) {
            $outPath = "C:\Users\User\방탈출\assets\sprites\frames\$($names[$i]).png"
            $trimmed.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
            Write-Output "$($names[$i]): $($trimmed.Width) x $($trimmed.Height) -> $outPath"
            $trimmed.Dispose()
        } else {
            Write-Output "$($names[$i]): EMPTY (fully transparent cell)"
        }
        $cell.Dispose()
        $i++
    }
}
$src.Dispose()
