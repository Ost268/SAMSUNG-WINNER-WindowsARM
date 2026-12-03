# Registers selected WINNER panel XMLs as DXE firmware-volume resources.
# Does not change DisplayDxe or activate panel routing. Dry run by default.
param(
    [Parameter(Mandatory=$true)][string]$AlohaRoot,
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
$root = Join-Path $AlohaRoot 'Platforms/SurfaceDuo1Pkg/Device/samsung-winner'
$fdf = Join-Path $root 'DXE.inc'
$raw = Join-Path $root 'Binaries/RawFiles'
$items = @(
    @{Name='ss_dsi_panel_S6E3XA0_AMB729WA01_QXGA.xml'; Guid='D6C81B6E-14B3-4C6F-B18B-20B3AE4BCE10'},
    @{Name='ss_dsi_panel_S6E3FA7_AMB458WJ01_HD.xml'; Guid='F7F9D89A-7C14-4851-A011-3D80E517E9B2'}
)
if (!(Test-Path -LiteralPath $fdf) -or !(Test-Path -LiteralPath $raw)) { throw "Invalid samsung-winner checkout: $root" }
$content = Get-Content -LiteralPath $fdf -Raw
if ($content -notmatch 'FILE FREEFORM' -or $content -notmatch 'Panel_truly_wqxga_dsc_cmd.xml') {
    throw 'DXE.inc does not match the reviewed firmware-volume layout.'
}
$add = @()
foreach ($item in $items) {
    $panel = Join-Path $raw $item.Name
    if (!(Test-Path -LiteralPath $panel)) { throw "Stage the XML first: $panel" }
    if ($content.Contains('SECTION UI = "' + $item.Name + '"')) {
        Write-Host "Already registered: $($item.Name)"
        continue
    }
    if ($content -match [regex]::Escape($item.Guid)) { throw "GUID collision in DXE.inc: $($item.Guid)" }
    $add += @"
FILE FREEFORM = $($item.Guid) {
    SECTION UI = "$($item.Name)"
    SECTION RAW = SurfaceDuo1Pkg/Device/`$(TARGET_DEVICE)/Binaries/RawFiles/$($item.Name)
}
"@
}
if ($add.Count -eq 0) { Write-Host 'No changes needed.'; exit 0 }
Write-Host "Proposed registrations:"
$add | ForEach-Object { Write-Host $_ }
if ($Apply) {
    $backup = $fdf + '.before-winner-panels.bak'
    if (!(Test-Path -LiteralPath $backup)) { Copy-Item -LiteralPath $fdf -Destination $backup }
    $new = $content.TrimEnd() + [Environment]::NewLine + [Environment]::NewLine + ($add -join ([Environment]::NewLine + [Environment]::NewLine)) + [Environment]::NewLine
    [System.IO.File]::WriteAllText($fdf, $new, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Updated: $fdf"
    Write-Host "Backup: $backup"
    Write-Warning 'Resource packaging only; DisplayDxe panel selection remains unverified. Do not flash based on this change alone.'
} else {
    Write-Host 'Dry run only. Re-run with -Apply to edit the local DXE.inc.'
}
