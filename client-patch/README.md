# Patch-H.mpq

This folder contains the client-side DBC patch for `mod-human-ud-hunters`. The
server gets its DBC additions from the `item_dbc` and `skillraceclassinfo_dbc`
tables in `data/sql/world/base/02_dbc_overrides.sql`; it does **not** need
replacement server DBC files.

## Contents

| DBC | Rows added |
| --- | --- |
| `CharBaseInfo.dbc` | `(1,3)` Human Hunter, `(5,3)` Undead Hunter |
| `Item.dbc` | Item IDs `900000-900005` (Taming Rods), `900010-900011` (letters) |
| `SkillRaceClassInfo.dbc` | Bows (45) and Daggers (173) for races 1+5; Guns (46) for race 1 |
| `CharStartOutfit.dbc` | Preview outfits for Human and Undead Hunters |

No `Spell.dbc` changes are needed: the six rods reuse the existing Taming Rod spell
`19688`, and the module's `SpellScript` completes the matching quest.

## Build

```powershell
python client-patch/build_patch.py
```

The script reads the client's own `Data/enUS/patch-enUS.MPQ`, modifies copies of the
four DBCs in `client-patch/build/` (gitignored), and packages
`client-patch/Patch-H.mpq` with `mpqcli`. It does not write inside the client
directory.

The script needs `mpqcli`. It will use `.agents/tools/mpq/mpqcli.exe` from the
server checkout when present, otherwise `mpqcli` from `PATH`; pass `--mpqcli` to
override. Pass `--client` to use a client other than `C:\Games\WOTLK`.

The resulting MPQ is unsigned. That is normal for a WoW 3.3.5a patch; `mpqcli
verify` only checks for a digital signature, so the build script validates each
file by reading it back instead.

## Install

Copy `Patch-H.mpq` into the client's `Data` folder. Keep the name exactly
`Patch-H.mpq` so it loads after the earlier patch letters. Delete
`Cache/WDB` before testing so the client re-queries the new items and quests.

## Rollback

Remove `Patch-H.mpq` from the client's `Data` folder and delete `Cache/WDB`.
