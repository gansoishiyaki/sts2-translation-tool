function Get-ModContext {
    param([string] $Root, [string] $ModName)

    $configPath = Join-Path $Root 'config.json'
    if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) {
        throw "config.json not found. Copy config.example.json to config.json and update paths for your environment."
    }
    $config = Read-JsonHashtable -Path $configPath
    if (-not $config.ContainsKey('mods') -or -not $config.mods.ContainsKey($ModName)) {
        throw "Mod '$ModName' is not defined in $configPath"
    }

    $mod = $config.mods[$ModName]
    foreach ($key in @('appId', 'workshopId', 'pckName')) {
        if (-not $mod.ContainsKey($key) -or [string]::IsNullOrWhiteSpace([string] $mod[$key])) {
            throw "Missing mods.$ModName.$key in $configPath"
        }
    }

    $modRoot = Join-Path $Root "mods/$ModName"
    $workshopDir = Join-Path ([string] $config.steam.workshop) "$($mod.appId)/$($mod.workshopId)"
    $context = @{
        Name        = $ModName
        Root        = $modRoot
        Extracted   = Join-Path $modRoot 'extracted'
        Work        = Join-Path $modRoot 'work'
        Output      = Join-Path $modRoot 'output'
        Backup      = Join-Path $modRoot "backup/$($mod.pckName)"
        GdreExe     = [string] $config.gdre.exe
        PckName     = [string] $mod.pckName
        WorkshopPck = Join-Path $workshopDir ([string] $mod.pckName)
    }

    foreach ($directory in @($context.Root, $context.Extracted, $context.Work, $context.Output, (Split-Path $context.Backup), (Join-Path $modRoot 'logs'))) {
        Ensure-Directory -Path $directory
    }
    return $context
}

function Get-CardPaths {
    param([hashtable] $Context, [string] $Character)
    $characterRoot = Join-Path $Context.Work $Character
    return @{
        English = Join-Path $characterRoot 'localization/eng/cards.json'
        Japanese = Join-Path $characterRoot 'localization/jpn/cards.json'
    }
}
