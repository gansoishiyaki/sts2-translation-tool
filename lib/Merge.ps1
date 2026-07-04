function Invoke-CardMerge {
    param([hashtable] $Context, [string] $Character)

    $paths = Get-CardPaths -Context $Context -Character $Character
    $english = Read-JsonHashtable -Path $paths.English
    $japanese = Read-JsonHashtable -Path $paths.Japanese
    $added = 0

    foreach ($key in $english.Keys) {
        if ($key.EndsWith('.description', [System.StringComparison]::Ordinal) -and -not $japanese.ContainsKey($key)) {
            $japanese[$key] = $english[$key]
            $added++
        }
    }

    Write-JsonHashtable -Data $japanese -Path $paths.Japanese
    Write-Host "${Character}: added $added missing card description(s)."
}
