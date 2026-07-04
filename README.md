# STS2 JP Tools

Slay the Spire 2のWorkshop MODをローカルで日本語化するためのPowerShell 7製CLIツールです。

現在は主にDownfallを対象として、英語ローカライズJSONの不足項目を日本語JSONへ追加し、GDRE ToolsでWorkshop版PCKへ反映できます。

## 必要なもの

- Windows
- PowerShell 7以上
- Steam版Slay the Spire 2
- Workshop版Downfall
- GDRE Tools

## 初期設定

`config.example.json` を `config.json` にコピーします。

```powershell
Copy-Item config.example.json config.json
```

作成した `config.json` のパスを自分の環境に合わせて変更してください。

```json
{
  "steam": {
    "workshop": "C:/Program Files (x86)/Steam/steamapps/workshop/content"
  },
  "gdre": {
    "exe": "C:/Tools/GDRE/gdre_tools.exe"
  },
  "mods": {
    "Downfall": {
      "appId": "2868840",
      "workshopId": "3747508091",
      "pckName": "Downfall.pck"
    }
  }
}
```

- `steam.workshop`: Steam Workshopの `content` ディレクトリ
- `gdre.exe`: `gdre_tools.exe` の場所
- `appId`: Slay the Spire 2のWorkshop App ID
- `workshopId`: MODのWorkshop ID
- `pckName`: 対象PCKのファイル名

`config.json` は環境固有のパスを含むためGit管理されません。

## 基本的な使い方

ゲームを終了してから実行してください。

### PCKを展開する

```powershell
./sts2.ps1 extract Downfall
```

展開結果は `mods/Downfall/extracted`、編集用コピーは `mods/Downfall/work` に作成されます。

### 翻訳原本を作業コピーへ適用する

```powershell
./tools/Apply-Translations.ps1 -Character Hermit -File cards
./tools/Apply-Translations.ps1 -Character Hexaghost -File cards
```

翻訳原本は `translations/Downfall/<キャラクター名>` に保存します。カード以外を適用する場合は、`-File relics` や `-File powers` のように指定します。

### Workshop版PCKへ反映する

```powershell
./sts2.ps1 patch Downfall Hermit
./sts2.ps1 patch Downfall Hexaghost
```

指定キャラクターに翻訳原本が存在するすべての日本語JSONをまとめてパッチします。初回のみ、元のPCKを `mods/Downfall/backup` にバックアップします。

### 元のPCKへ戻す

```powershell
./sts2.ps1 restore Downfall
```

### mergeとpatchを続けて実行する

```powershell
./sts2.ps1 build Downfall Hermit
```

`merge` は英語版 `cards.json` に存在し、日本語版に不足している `.description` だけを追加します。既存の日本語タイトルや説明は上書きしません。

## 確認コマンド

```powershell
# 作業コピー内のキャラクター一覧
./sts2.ps1 list Downfall

# カード翻訳の進捗
./sts2.ps1 stats Downfall

# 進捗Markdownを再生成
./tools/Update-TranslationDocs.ps1
```

翻訳対象は `TRANSLATION_FILES.md`、現在の進捗は `TRANSLATION_PROGRESS.md`、次回の再開地点は `RESUME.md` に記録されます。

## ディレクトリ

```text
translations/       Git管理する翻訳原本
mods/*/work/        編集・パッチ用の作業コピー（Git管理外）
mods/*/extracted/   PCK展開結果（Git管理外）
mods/*/output/      生成したPCK（Git管理外）
mods/*/backup/      元PCKのバックアップ（Git管理外）
```

Workshopの更新によってパッチ済みPCKが置き換わる場合があります。更新後は内容を確認してから、翻訳の再適用とパッチを行ってください。
