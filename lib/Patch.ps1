function Invoke-ModPatch {
    param([hashtable] $Context, [string] $Character)

    $paths = Get-CardPaths -Context $Context -Character $Character
    Assert-FileExists -Path $paths.Japanese -Description 'Japanese cards JSON'
    Assert-FileExists -Path $Context.WorkshopPck -Description 'Workshop PCK'

    if (-not (Test-Path -LiteralPath $Context.Backup -PathType Leaf)) {
        Copy-Item -LiteralPath $Context.WorkshopPck -Destination $Context.Backup
        Write-Host "Original PCK backed up to: $($Context.Backup)"
    }

    $outputPck = Join-Path $Context.Output $Context.PckName
    if (Test-Path -LiteralPath $outputPck) {
        Remove-Item -LiteralPath $outputPck -Force
    }
    Invoke-Gdre -Context $Context -Arguments @(
        '--headless',
        "--pck-patch=$($Context.WorkshopPck)",
        "--patch-file=$($paths.Japanese)=res://$Character/localization/jpn/cards.json",
        "--output=$outputPck"
    )
    Assert-FileExists -Path $outputPck -Description 'Patched PCK output'
    Copy-Item -LiteralPath $outputPck -Destination $Context.WorkshopPck -Force
    Write-Host "Patched Workshop PCK: $($Context.WorkshopPck)"
}
