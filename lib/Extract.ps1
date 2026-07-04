function Invoke-ModExtract {
    param([hashtable] $Context)

    Assert-FileExists -Path $Context.WorkshopPck -Description 'Workshop PCK'
    Get-ChildItem -LiteralPath $Context.Extracted -Force | Remove-Item -Recurse -Force

    Invoke-Gdre -Context $Context -Arguments @(
        '--headless',
        "--extract=$($Context.WorkshopPck)",
        "--output=$($Context.Extracted)"
    )

    # Do not discard an existing working copy unless extraction completed successfully.
    Get-ChildItem -LiteralPath $Context.Work -Force | Remove-Item -Recurse -Force
    Get-ChildItem -LiteralPath $Context.Extracted -Force | Copy-Item -Destination $Context.Work -Recurse -Force
    Write-Host "Extracted to: $($Context.Extracted)"
    Write-Host "Working copy: $($Context.Work)"
}
