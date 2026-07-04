#requires -Version 7.0

[CmdletBinding()]
param(
    [string] $ModName = 'Downfall'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Split-Path $PSScriptRoot -Parent
$workRoot = Join-Path $root "mods/$ModName/work"
$filesDocument = Join-Path $root 'TRANSLATION_FILES.md'
$progressDocument = Join-Path $root 'TRANSLATION_PROGRESS.md'

if (-not (Test-Path -LiteralPath $workRoot -PathType Container)) {
    throw "Working directory not found: $workRoot. Run ./sts2.ps1 extract $ModName first."
}

function Read-LocaleJson {
    param([string] $Path)
    return Get-Content -LiteralPath $Path -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
}

function Get-FileProgress {
    param([System.IO.FileInfo] $EnglishFile)

    $relative = [IO.Path]::GetRelativePath($workRoot, $EnglishFile.FullName).Replace('\', '/')
    $jpRelative = $relative -replace '/eng/', '/jpn/'
    $jpPath = Join-Path $workRoot $jpRelative
    $english = Read-LocaleJson -Path $EnglishFile.FullName
    $japanese = if (Test-Path -LiteralPath $jpPath -PathType Leaf) { Read-LocaleJson -Path $jpPath } else { $null }
    $present = if ($null -eq $japanese) { 0 } else { @($english.Keys | Where-Object { $japanese.ContainsKey($_) }).Count }
    $sameAsEnglish = if ($null -eq $japanese) { 0 } else {
        @($english.Keys | Where-Object { $japanese.ContainsKey($_) -and [string] $japanese[$_] -ceq [string] $english[$_] }).Count
    }
    $translated = $present - $sameAsEnglish
    $missing = $english.Count - $present

    [pscustomobject]@{
        Character = $relative.Split('/')[0]
        File = $EnglishFile.Name
        EnglishPath = $relative
        JapanesePath = $jpRelative
        HasJapaneseFile = $null -ne $japanese
        Total = $english.Count
        Present = $present
        Translated = $translated
        EnglishPlaceholder = $sameAsEnglish
        Missing = $missing
        Percent = if ($english.Count) { [math]::Round(100 * $translated / $english.Count, 1) } else { 100 }
    }
}

function Get-KeyTypeProgress {
    param($Row, [string] $Suffix)
    $english = Read-LocaleJson -Path (Join-Path $workRoot $Row.EnglishPath)
    $jpPath = Join-Path $workRoot $Row.JapanesePath
    $japanese = if (Test-Path -LiteralPath $jpPath -PathType Leaf) { Read-LocaleJson -Path $jpPath } else { @{} }
    $keys = @($english.Keys | Where-Object { $_.EndsWith($Suffix, [StringComparison]::Ordinal) })
    $present = @($keys | Where-Object { $japanese.ContainsKey($_) }).Count
    $same = @($keys | Where-Object { $japanese.ContainsKey($_) -and [string] $japanese[$_] -ceq [string] $english[$_] }).Count
    return [pscustomobject]@{ Total = $keys.Count; Present = $present; Translated = $present - $same; English = $same; Missing = $keys.Count - $present }
}

$englishFiles = @(Get-ChildItem -LiteralPath $workRoot -Recurse -File -Filter '*.json' |
    Where-Object { $_.FullName -match '[\\/]localization[\\/]eng[\\/]' } |
    Sort-Object FullName)
$rows = @($englishFiles | ForEach-Object { Get-FileProgress -EnglishFile $_ })
$cards = @($rows | Where-Object File -eq 'cards.json')
$backlog = @($rows | Where-Object File -ne 'cards.json')
$now = Get-Date -Format 'yyyy-MM-dd HH:mm zzz'

$fileLines = [Collections.Generic.List[string]]::new()
$fileLines.Add('# 翻訳対象ファイル一覧')
$fileLines.Add('')
$fileLines.Add("最終集計: $now")
$fileLines.Add("対象: ``mods/$ModName/work/*/localization/eng/*.json``")
$fileLines.Add('`[x]` はキーが揃い、英語と異なる値になったファイル。固有名詞など英日同一で正しい値は、完了時に手動確認する。')
$fileLines.Add('')
$fileLines.Add('## 現在のスコープ: cards.json')
$fileLines.Add('')
foreach ($row in $cards) {
    $checked = if ($row.Missing -eq 0 -and $row.EnglishPlaceholder -eq 0) { 'x' } else { ' ' }
    $fileLines.Add("- [$checked] ``$($row.JapanesePath)`` — $($row.Translated)/$($row.Total) 翻訳判定、欠落 $($row.Missing)、英語のまま $($row.EnglishPlaceholder)")
}
$fileLines.Add('')
$fileLines.Add('## バックログ')
$fileLines.Add('')
$fileLines.Add('カード完了後の候補。ゲームへの適用機能は現状 `cards.json` のみ対応。')
$fileLines.Add('')
foreach ($group in ($backlog | Group-Object Character)) {
    $fileLines.Add("### $($group.Name)")
    $fileLines.Add('')
    foreach ($row in $group.Group) {
        $checked = if ($row.Missing -eq 0 -and $row.EnglishPlaceholder -eq 0) { 'x' } else { ' ' }
        $jpState = if ($row.HasJapaneseFile) { 'jpnあり' } else { 'jpn未作成' }
        $fileLines.Add("- [$checked] ``$($row.JapanesePath)`` — $jpState、$($row.Translated)/$($row.Total) 翻訳判定")
    }
    $fileLines.Add('')
}
Set-Content -LiteralPath $filesDocument -Value $fileLines -Encoding utf8NoBOM

$progressLines = [Collections.Generic.List[string]]::new()
$progressLines.Add('# 翻訳進捗')
$progressLines.Add('')
$progressLines.Add("最終集計: $now")
$progressLines.Add('')
$progressLines.Add('「翻訳済み」は英語値と異なる日本語側の値。「英語のまま」は仮置きまたは要確認。数値はキー単位。')
$progressLines.Add('')
$progressLines.Add('## cards.json')
$progressLines.Add('')
$progressLines.Add('| キャラクター | Title 翻訳済/総数 | Description 翻訳済/総数 | Description 英語のまま | Description 欠落 | 状態 |')
$progressLines.Add('|---|---:|---:|---:|---:|---|')
foreach ($row in $cards) {
    $titles = Get-KeyTypeProgress -Row $row -Suffix '.title'
    $descriptions = Get-KeyTypeProgress -Row $row -Suffix '.description'
    $state = if ($descriptions.Missing -eq 0 -and $descriptions.English -eq 0) { '完了候補' } elseif ($descriptions.Present -gt 0) { '作業中' } else { '未着手' }
    $progressLines.Add("| $($row.Character) | $($titles.Translated)/$($titles.Total) | $($descriptions.Translated)/$($descriptions.Total) | $($descriptions.English) | $($descriptions.Missing) | $state |")
}
$progressLines.Add('')
$progressLines.Add('## 全ローカライズ概要')
$progressLines.Add('')
$progressLines.Add("- 英語ファイル: $($rows.Count)")
$progressLines.Add("- 日本語ファイルあり: $(@($rows | Where-Object HasJapaneseFile).Count)")
$progressLines.Add("- 日本語ファイル未作成: $(@($rows | Where-Object { -not $_.HasJapaneseFile }).Count)")
$progressLines.Add("- 英語キー総数: $(($rows | Measure-Object Total -Sum).Sum)")
$progressLines.Add("- 翻訳済み判定: $(($rows | Measure-Object Translated -Sum).Sum)")
$progressLines.Add("- 英語のまま: $(($rows | Measure-Object EnglishPlaceholder -Sum).Sum)")
$progressLines.Add("- 日本語側に欠落: $(($rows | Measure-Object Missing -Sum).Sum)")
$progressLines.Add('')
$progressLines.Add('## 更新方法')
$progressLines.Add('')
$progressLines.Add('```powershell')
$progressLines.Add('./tools/Update-TranslationDocs.ps1')
$progressLines.Add('```')
Set-Content -LiteralPath $progressDocument -Value $progressLines -Encoding utf8NoBOM

Write-Host "Updated: $filesDocument"
Write-Host "Updated: $progressDocument"
