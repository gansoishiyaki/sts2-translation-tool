#requires -Version 7.0

[CmdletBinding()]
param(
    [string] $ModName = 'Downfall',
    [Parameter(Mandatory)] [string] $Character,
    [string] $File = 'cards'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$translationRoot = Join-Path $root "translations/$ModName/$Character"
$descriptionPath = Join-Path $translationRoot "$File.descriptions.json"
$fullPath = Join-Path $translationRoot "$File.json"
$translationPath = if (Test-Path -LiteralPath $descriptionPath -PathType Leaf) { $descriptionPath } else { $fullPath }
$targetPath = Join-Path $root "mods/$ModName/work/$Character/localization/jpn/$File.json"

if (-not (Test-Path -LiteralPath $translationPath -PathType Leaf)) { throw "Translation file not found: $translationPath" }

$translations = Get-Content -LiteralPath $translationPath -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
$target = if (Test-Path -LiteralPath $targetPath -PathType Leaf) {
    Get-Content -LiteralPath $targetPath -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
} else {
    $null = New-Item -ItemType Directory -Path (Split-Path $targetPath) -Force
    [ordered]@{}
}
foreach ($key in $translations.Keys) { $target[$key] = $translations[$key] }
$target | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $targetPath -Encoding utf8NoBOM
Write-Host "Applied $($translations.Count) translations to: $targetPath"
