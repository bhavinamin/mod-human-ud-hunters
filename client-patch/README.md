# Patch-H.mpq

This folder contains the client-side DBC patch for `mod-human-ud-hunters`. The
server gets its DBC additions from the `item_dbc` and `skillraceclassinfo_dbc`
tables in `data/sql/world/base/02_dbc_overrides.sql` and the custom spell
rows in `data/sql/world/base/07_taming_spells.sql`; it does **not** need
replacement server DBC files.

The patch has been rebuilt as neutral-locale and includes skill eligibility rows
needed for compatibility with the mod-playerbots AzerothCore fork:
<https://github.com/mod-playerbots/azerothcore-wotlk>.

## Contents

| DBC | Rows added |
| --- | --- |
| `CharBaseInfo.dbc` | `(1,3)` Human Hunter, `(5,3)` Undead Hunter |
| `Item.dbc` | Item IDs `900000-900005` (Taming Rods), `900010-900011` (letters) |
| `SkillRaceClassInfo.dbc` | Bows (45), Daggers (173), Guns (46), and Axes (44) for races 1+5; 2H Swords (55) for race 1 |
| `CharStartOutfit.dbc` | Preview outfits for Human and Undead Hunters |
| `Spell.dbc` | Six custom Taming Rod aura spells and six quest-complete spells |
| `CreatureFamily.dbc` | Custom Diseased Bear family (100) for the Diseased Black Bear |

The checked-in `Patch-H.mpq` is prebuilt; users only need the Install section.

The six rods use custom aura spells; the module `AuraScript` completes the
matching quest when the aura is removed. Existing core-race Taming Rods are
untouched.

## Install

Copy `Patch-H.mpq` into the client's root `Data` folder. The archive is
neutral-locale, so it does **not** need a second copy under locale-specific
folders such as `Data\enUS\`.

Keep the name `Patch-H.mpq` unless another custom patch loads after it and
overrides its DBC rows. In that case, rename the root `Data` copy to a later
unused patch letter, for example `patch-Z.mpq`.

Fully exit the client and delete `Cache/WDB` before testing so the client loads
the MPQ again and re-queries the new items and quests. A logout is not enough;
MPQs are loaded only at process startup.

## Rollback

Remove the patch MPQ from the client's root `Data` folder and delete
`Cache/WDB`.
