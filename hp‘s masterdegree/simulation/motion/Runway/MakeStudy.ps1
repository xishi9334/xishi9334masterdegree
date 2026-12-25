$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$target = Join-Path $PSScriptRoot 'Study'
if (Test-Path -LiteralPath $target) { throw "Study already exists. Keep existing work and open Study/Models/analysis1." }
foreach ($name in 'Models','Tables') {
    $folder = Join-Path $root $name
    if (-not (Test-Path -LiteralPath $folder)) {throw "Missing $folder"}
    foreach ($file in (Get-ChildItem -LiteralPath $folder -File -Recurse | Where-Object Length -lt 256)) {
        if ((Get-Content -LiteralPath $file.FullName -TotalCount 1) -match 'git-lfs.github.com') {throw "Run git lfs pull before creating Study"}
    }
}
New-Item -ItemType Directory -Path $target | Out-Null
foreach ($name in 'Models','Tables') {Copy-Item -LiteralPath (Join-Path $root $name) -Destination $target -Recurse}
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'GlobalFixedToGroundPart.CATPart') -Destination (Join-Path $target 'Models/analysis1/GlobalFixedToGroundPart.CATPart') -Force
Write-Output "Open $target/Models/analysis1/Yasuo_Analysis1.CATAnalysis"
Write-Output "Set Working Folder to Model Folder before Compute. Ignore previous results until Compute completes."
