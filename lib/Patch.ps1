function Invoke-ModPatch {
    param([hashtable] $Context, [string] $Character)

    Assert-FileExists -Path $Context.WorkshopPck -Description 'Workshop PCK'

    $repositoryRoot = Split-Path (Split-Path $Context.Root -Parent) -Parent
    $translationRoot = Join-Path $repositoryRoot "translations/$($Context.Name)/$Character"
    $patches = [Collections.Generic.List[object]]::new()
    if (Test-Path -LiteralPath $translationRoot -PathType Container) {
        foreach ($translation in (Get-ChildItem -LiteralPath $translationRoot -File -Filter '*.json' | Sort-Object Name)) {
            $fileName = $translation.Name -replace '\.descriptions\.json$', '.json'
            $localPath = Join-Path $Context.Work "$Character/localization/jpn/$fileName"
            Assert-FileExists -Path $localPath -Description "Japanese $fileName"
            $patches.Add([pscustomobject]@{ Local = $localPath; Resource = "res://$Character/localization/jpn/$fileName" })
        }
    }
    if ($patches.Count -eq 0) {
        $paths = Get-CardPaths -Context $Context -Character $Character
        Assert-FileExists -Path $paths.Japanese -Description 'Japanese cards JSON'
        $patches.Add([pscustomobject]@{ Local = $paths.Japanese; Resource = "res://$Character/localization/jpn/cards.json" })
    }

    if (-not (Test-Path -LiteralPath $Context.Backup -PathType Leaf)) {
        Copy-Item -LiteralPath $Context.WorkshopPck -Destination $Context.Backup
        Write-Host "Original PCK backed up to: $($Context.Backup)"
    }

    $outputPck = Join-Path $Context.Output $Context.PckName
    if (Test-Path -LiteralPath $outputPck) {
        Remove-Item -LiteralPath $outputPck -Force
    }
    $arguments = [Collections.Generic.List[string]]@(
        '--headless',
        "--pck-patch=$($Context.WorkshopPck)"
    )
    foreach ($patch in $patches) {
        $arguments.Add("--patch-file=$($patch.Local)=$($patch.Resource)")
    }
    $arguments.Add("--output=$outputPck")
    Invoke-Gdre -Context $Context -Arguments $arguments
    Assert-FileExists -Path $outputPck -Description 'Patched PCK output'
    Copy-Item -LiteralPath $outputPck -Destination $Context.WorkshopPck -Force
    Write-Host "Patched $($patches.Count) localization file(s) into Workshop PCK: $($Context.WorkshopPck)"
}
