Add-Type -AssemblyName System.Drawing

function Is-Magenta($c) {
    # magenta-ish: red and blue both high and close to each other, green much lower
    return ($c.R -gt 140) -and ($c.B -gt 140) -and ($c.G -lt ([Math]::Min($c.R, $c.B) - 40))
}

function Trim-Alpha($bmp) {
    $minX = $bmp.Width; $minY = $bmp.Height; $maxX = -1; $maxY = -1
    for ($y = 0; $y -lt $bmp.Height; $y += 1) {
        for ($x = 0; $x -lt $bmp.Width; $x += 1) {
            if ($bmp.GetPixel($x, $y).A -gt 15) {
                if ($x -lt $minX) { $minX = $x }
                if ($y -lt $minY) { $minY = $y }
                if ($x -gt $maxX) { $maxX = $x }
                if ($y -gt $maxY) { $maxY = $y }
            }
        }
    }
    if ($maxX -lt 0) { return $null }
    $pad = 3
    $minX = [Math]::Max(0, $minX - $pad)
    $minY = [Math]::Max(0, $minY - $pad)
    $maxX = [Math]::Min($bmp.Width - 1, $maxX + $pad)
    $maxY = [Math]::Min($bmp.Height - 1, $maxY + $pad)
    $rect = New-Object System.Drawing.Rectangle($minX, $minY, ($maxX-$minX+1), ($maxY-$minY+1))
    return $bmp.Clone($rect, $bmp.PixelFormat)
}

$root = Join-Path (Get-Item "C:\Users\User").FullName "방탈출"
$srcPath = Join-Path $root "..\Downloads\player-sheet-magenta.png" | Resolve-Path
$src = New-Object System.Drawing.Bitmap([System.Drawing.Bitmap]::FromFile($srcPath))

for ($y = 0; $y -lt $src.Height; $y++) {
    for ($x = 0; $x -lt $src.Width; $x++) {
        $c = $src.GetPixel($x, $y)
        if (Is-Magenta $c) {
            $src.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(0,0,0,0))
        }
    }
}

$keyedPath = Join-Path $root "assets\sprites\player-sheet-keyed.png"
$src.Save($keyedPath, [System.Drawing.Imaging.ImageFormat]::Png)
Write-Output "keyed saved: $keyedPath"

$cols = 3; $rows = 2
$cw = [Math]::Floor($src.Width / $cols)
$ch = [Math]::Floor($src.Height / $rows)
$names = @("down_walk1","down_walk2","down_idle","up_walk1","up_walk2","right_point")
$outDir = Join-Path $root "assets\sprites\frames"

$i = 0
for ($r = 0; $r -lt $rows; $r++) {
    for ($c = 0; $c -lt $cols; $c++) {
        $rect = New-Object System.Drawing.Rectangle(($c*$cw), ($r*$ch), $cw, $ch)
        $cell = $src.Clone($rect, $src.PixelFormat)
        $trimmed = Trim-Alpha $cell
        if ($null -ne $trimmed) {
            $outPath = Join-Path $outDir "$($names[$i]).png"
            $trimmed.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
            Write-Output "$($names[$i]): $($trimmed.Width) x $($trimmed.Height)"
            $trimmed.Dispose()
        } else {
            Write-Output "$($names[$i]): EMPTY"
        }
        $cell.Dispose()
        $i++
    }
}
$src.Dispose()
