# STS2 JP Tools

PowerShell 7 CLI for supplementing missing Japanese localization descriptions in Slay the Spire 2 Workshop mods and patching them back into a PCK.

## Requirements

- Windows and PowerShell 7+
- GDRE Tools (configure `gdre.exe` in `config.json`)
- Steam Workshop mod path configured in `config.json`

## Usage

```powershell
./sts2.ps1 extract Downfall
./sts2.ps1 merge Downfall Hermit
./sts2.ps1 patch Downfall Hermit
# merge + patch
./sts2.ps1 build Downfall Hermit
./sts2.ps1 restore Downfall
./sts2.ps1 list Downfall
./sts2.ps1 stats Downfall
```

`merge` only adds `.description` keys absent from `jpn/cards.json`; it never replaces existing titles or descriptions. `patch` creates `mods/<mod>/backup/<name>.pck` once, before replacing the Workshop PCK. Keep this backup if you want `restore` to remain available.

## Workflow

1. Close the game and run `extract`.
2. Run `merge`, then edit the resulting Japanese JSON under `mods/<mod>/work` as needed.
3. Close the game and run `patch`, or use `build` to merge and patch in one command.
4. Use `restore` to return to the original PCK.

Workshop updates may replace the patched PCK. After a mod update, remove or archive the old backup only after deciding which upstream version should become the new restore point.
