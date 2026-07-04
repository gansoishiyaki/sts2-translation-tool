#requires -Version 7.0

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet('extract', 'merge', 'patch', 'build', 'restore', 'list', 'stats')]
    [string] $Command,

    [Parameter(Position = 1)]
    [string] $ModName,

    [Parameter(Position = 2)]
    [string] $Character
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
. (Join-Path $root 'lib/Common.ps1')
. (Join-Path $root 'lib/Config.ps1')
. (Join-Path $root 'lib/Extract.ps1')
. (Join-Path $root 'lib/Merge.ps1')
. (Join-Path $root 'lib/Patch.ps1')
. (Join-Path $root 'lib/Restore.ps1')
. (Join-Path $root 'lib/Stats.ps1')

if (-not $Command) {
    Show-Usage
    exit 1
}

if (-not $ModName) {
    throw "Mod name is required. Example: ./sts2.ps1 $Command Downfall"
}

$context = Get-ModContext -Root $root -ModName $ModName

switch ($Command) {
    'extract' { Invoke-ModExtract -Context $context }
    'merge' {
        Assert-CharacterArgument -Character $Character -Command $Command
        Invoke-CardMerge -Context $context -Character $Character
    }
    'patch' {
        Assert-CharacterArgument -Character $Character -Command $Command
        Invoke-ModPatch -Context $context -Character $Character
    }
    'build' {
        Assert-CharacterArgument -Character $Character -Command $Command
        Invoke-CardMerge -Context $context -Character $Character
        Invoke-ModPatch -Context $context -Character $Character
    }
    'restore' { Invoke-ModRestore -Context $context }
    'list' { Get-ModCharacters -Context $context | ForEach-Object { $_ } }
    'stats' { Show-ModStats -Context $context }
}
