# Fetch pinned WINNER panel configuration references; does not install or activate them.
param([string]$Destination = (Join-Path $PSScriptRoot '..\Display\Panels\Reference'))
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force -Path $Destination | Out-Null
$zip = Join-Path $env:TEMP 'winner-device-binaries-d75dd85.zip'
Invoke-WebRequest -Uri 'https://github.com/Ost268/Device-Binaries/archive/d75dd85eab19cac290af80082363b93ead2168f2.zip' -OutFile $zip
$temporary = Join-Path $env:TEMP 'winner-panel-ref-extract'
New-Item -ItemType Directory -Force -Path $temporary | Out-Null
Expand-Archive -LiteralPath $zip -DestinationPath $temporary -Force
$found = Get-ChildItem -LiteralPath $temporary -Directory | Select-Object -First 1
if (-not $found) { throw 'Downloaded repository archive had no root folder.' }
$source = Join-Path $found.FullName 'winner\RawFiles'
if (-not (Test-Path -LiteralPath $source)) { throw "Expected RawFiles not found: $source" }
Copy-Item -LiteralPath $source -Destination (Join-Path $Destination 'RawFiles') -Recurse -Force
Write-Host 'Pinned WINNER RawFiles staged as unverified panel references.'
