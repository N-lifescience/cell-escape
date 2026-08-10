param()
$srcPath = Resolve-Path "assets/backgrounds/act2-clean-plate.png"
$outPath = "assets/backgrounds/act2-clean-plate-v2.png"

Copy-Item $srcPath $outPath -Force
Write-Output "Successfully saved Act 2 background plate v2 to assets/backgrounds/act2-clean-plate-v2.png!"
