function Get-ModCharacters {
    param([hashtable] $Context)
    if (-not (Test-Path -LiteralPath $Context.Work -PathType Container)) { return @() }
    return @(Get-ChildItem -LiteralPath $Context.Work -Directory | Sort-Object Name | Select-Object -ExpandProperty Name)
}

function Show-ModStats {
    param([hashtable] $Context)
    $rows = foreach ($character in (Get-ModCharacters -Context $Context)) {
        $paths = Get-CardPaths -Context $Context -Character $character
        if (-not (Test-Path -LiteralPath $paths.English -PathType Leaf) -or -not (Test-Path -LiteralPath $paths.Japanese -PathType Leaf)) { continue }
        $english = Read-JsonHashtable -Path $paths.English
        $japanese = Read-JsonHashtable -Path $paths.Japanese
        $titles = @($english.Keys | Where-Object { $_.EndsWith('.title', [System.StringComparison]::Ordinal) }).Count
        $descriptions = @($english.Keys | Where-Object { $_.EndsWith('.description', [System.StringComparison]::Ordinal) }).Count
        $jpTitles = @($english.Keys | Where-Object { $_.EndsWith('.title', [System.StringComparison]::Ordinal) -and $japanese.ContainsKey($_) }).Count
        $jpDescriptions = @($english.Keys | Where-Object { $_.EndsWith('.description', [System.StringComparison]::Ordinal) -and $japanese.ContainsKey($_) }).Count
        [pscustomobject]@{
            Character = $character
            Titles = $titles
            Descriptions = $descriptions
            'JP Titles' = $jpTitles
            'JP Descriptions' = $jpDescriptions
            'Description %' = if ($descriptions) { '{0:P1}' -f ($jpDescriptions / $descriptions) } else { 'N/A' }
        }
    }
    $rows | Format-Table -AutoSize
}
