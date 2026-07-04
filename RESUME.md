# 作業再開メモ

## 現在地

- Downfall PCKの展開、バックアップ、カードJSONのパッチ機能を実装済み。
- Hermit `cards.json`: description 91件を翻訳・検証・Workshop PCKへ反映済み。
- Hermitの小規模ファイル: `afflictions`、`card_keywords`、`card_modifiers`、`characters`、`events`、`potions` の翻訳原本を作成し、workへ適用済み。
- Hermit `relics.json`: 42キーを翻訳し、workとWorkshop PCKへ適用済み。
- Hermitの翻訳済み8ファイル（168キー）をWorkshop PCKへ反映済み。
- patchは、翻訳原本が存在する複数の日本語JSONを一括反映できる。
- 環境固有の絶対パスは、Git管理外の `LOCAL_PATHS.md` に記録済み。

## 次にやること

1. Hermit `powers.json`（90キー）を翻訳する。
2. Hermit `ancients.json`（111キー）を翻訳する。
3. 進捗ドキュメントを更新する。
4. ゲーム内で用語と表示崩れを確認する。

## 再開コマンド

```powershell
./tools/Apply-Translations.ps1 -Character Hermit -File powers
./tools/Update-TranslationDocs.ps1
```

## 用語

- Bruise: 傷
- Dead On: デッド-オン
- Rugged: 不屈（ゲーム内確認候補）
- Vigor: 活力
- Concentrate / Concentration: 集中
- 二人称の「あなた」は原則省略する。
