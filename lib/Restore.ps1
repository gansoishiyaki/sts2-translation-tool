function Invoke-ModRestore {
    param([hashtable] $Context)
    Assert-FileExists -Path $Context.Backup -Description 'Backup PCK'
    Ensure-Directory -Path (Split-Path $Context.WorkshopPck)
    Copy-Item -LiteralPath $Context.Backup -Destination $Context.WorkshopPck -Force
    Write-Host "Restored Workshop PCK from: $($Context.Backup)"
}
