# Stages the two selected WINNER panel definitions into a local Project Aloha clone.
# Safe by default: does not modify UEFI firmware or install either panel.
param(
    [Parameter(Mandatory=$true)][string]$AlohaRoot,
    [switch]$Apply,
    [string]$Revision = 'd75dd85eab19cac290af80082363b93ead2168f2'
)
$ErrorActionPreference = 'Stop'
$selected = @(
    @{ Role='inner'; Name='ss_dsi_panel_S6E3XA0_AMB729WA01_QXGA.xml'; Width='2152'; Height='1536'; Mapping='00'; Dsc='True' },
    @{ Role='cover'; Name='ss_dsi_panel_S6E3FA7_AMB458WJ01_HD.xml'; Width='720'; Height='1680'; Mapping='01'; Dsc='False' }
)
$device = Join-Path $AlohaRoot 'Platforms/SurfaceDuo1Pkg/Device/samsung-winner'
$pcd = Join-Path $device 'PcdsFixedAtBuild.dsc.inc'
$raw = Join-Path $device 'Binaries/RawFiles'
if (!(Test-Path -LiteralPath $pcd) -or !(Test-Path -LiteralPath $raw)) {
    throw 'Not a recognized Project Aloha samsung-winner checkout.'
}
$pcdText = Get-Content -LiteralPath $pcd -Raw
if ($pcdText -notmatch 'PcdMipiFrameBufferWidth\|2152' -or
    $pcdText -notmatch 'PcdMipiFrameBufferHeight\|1536') {
    throw 'Unexpected winner framebuffer dimensions. Investigate before staging panel files.'
}
$sourceBase = 'https://raw.githubusercontent.com/Ost268/Device-Binaries/' + $Revision + '/winner/RawFiles/'
foreach ($item in $selected) {
    $url = $sourceBase + $item.Name
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) $item.Name
    Invoke-WebRequest -Uri $url -OutFile $temp
    # Qualcomm panel XML fragments can start with indentation before the XML
    # declaration and contain several top-level elements rather than one root.
    # Normalize a COPY only for validation; preserve the downloaded file bytes.
    $panelText = Get-Content -LiteralPath $temp -Raw
    $panelText = $panelText.TrimStart([char[]]@([char]0xFEFF, [char]0x20, [char]0x09, [char]0x0D, [char]0x0A))
    $panelText = [regex]::Replace($panelText, '^<\?xml\b[^>]*\?>', '')
    $xml = New-Object System.Xml.XmlDocument
    $xml.LoadXml('<WinnerPanel>' + $panelText + '</WinnerPanel>')
    $widthNode = $xml.SelectSingleNode('/WinnerPanel/Group[@id="Active Timing"]/HorizontalActive')
    $heightNode = $xml.SelectSingleNode('/WinnerPanel/Group[@id="Active Timing"]/VerticalActive')
    if ($null -eq $widthNode -or $null -eq $heightNode) {
        throw "Panel timing fields not found in $($item.Name)"
    }
    $width = $widthNode.InnerText.Trim()
    $height = $heightNode.InnerText.Trim()
    $mapping = ([string]$xml.SelectSingleNode('//DSIControllerMapping').InnerText).Trim()
    $dscNode = $xml.SelectSingleNode('//DSIDSCEnable')
    $dsc = if ($null -eq $dscNode) { 'False' } else { ([string]$dscNode.InnerText).Trim() }
    if ($width -ne $item.Width -or $height -ne $item.Height -or
        $mapping -ne $item.Mapping -or $dsc -ne $item.Dsc) {
        throw "Panel metadata mismatch for $($item.Name): $width x $height DSI=$mapping DSC=$dsc"
    }
    Write-Host "Validated $($item.Role): $($item.Name) ($width x $height), DSI $mapping, DSC $dsc"
    if ($Apply) {
        $dest = Join-Path $raw $item.Name
        if (Test-Path -LiteralPath $dest) {
            $bak = $dest + '.winner-backup'
            if (!(Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $dest -Destination $bak }
        }
        Copy-Item -LiteralPath $temp -Destination $dest -Force
        Write-Host "Staged: $dest"
    }
}
if (-not $Apply) {
    Write-Host 'Dry run: no files inside the UEFI checkout were modified. Use -Apply to stage reference XMLs.'
} else {
    Write-Warning 'Reference XML files staged only. Firmware display dispatch/selection has NOT been changed. Do NOT flash based on this staging step.'
}
