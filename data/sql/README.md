# Module SQL

This directory contains the server-side install for `mod-human-ud-hunters`.
Everything targets `acore_world`; the module does not change `acore_characters` or
`acore_auth`.

The SQL uses AzerothCore's current `playercreateinfo` mask columns and includes
server-side DBC override rows needed by the mod-playerbots AzerothCore fork:
<https://github.com/mod-playerbots/azerothcore-wotlk>.

## Files

Apply in filename order from `data/sql/world/base/`:

| File | Contents |
| --- | --- |
| `01_playercreateinfo.sql` | Human/Undead Hunter creation rows, action bars, skills, starting items |
| `02_dbc_overrides.sql` | `item_dbc` rows and `skillraceclassinfo_dbc` rows for custom hunter weapon-skill eligibility |
| `03_items.sql` | The six Taming Rods, Etched Letter, Etched Scroll, and page text |
| `04_creatures.sql` | Trainers, Diseased Black Bear, spawns, equipment, trainer links |
| `05_quests.sql` | Etched Letter/Scroll, The Hunter's Path, Taming, Training, quest text, quest links, rod spell scripts |
| `06_guards.sql` | Stormwind/Undercity guard class-trainer gossip and POI entries |
| `07_taming_spells.sql` | Server-side `spell_dbc` rows for the six custom taming spells |
| `08_pet_family.sql` | Custom Diseased Bear pet family (spell-less, 1.0 scale) |

`data/sql/uninstall.sql` removes every row the module adds.

## Install

1. **Apply after `mod-individual-progression`.** That module's
   `player_starting_skillbars.sql` deletes and reinserts `playercreateinfo_action`
   rows, so this module's action bars must be written afterwards.
2. **Snapshot first.** At minimum:
   `python .agents/tools/db_snapshot.py snapshot --db acore_world --tables playercreateinfo,playercreateinfo_action,playercreateinfo_skills,playercreateinfo_item,item_template,item_dbc,skillraceclassinfo_dbc,spell_dbc,creaturefamily_dbc,creature_template,creature,creature_template_model,creature_default_trainer,creature_equip_template,quest_template,quest_template_addon,quest_offer_reward,quest_request_items,quest_details,creature_queststarter,creature_questender,page_text,spell_script_names,gossip_menu_option,points_of_interest --name before-human-ud-hunters`
3. Run the files in order:

   Linux/macOS:

   ```bash
   mysql -h 127.0.0.1 -u root -p acore_world < data/sql/world/base/01_playercreateinfo.sql
   mysql -h 127.0.0.1 -u root -p acore_world < data/sql/world/base/02_dbc_overrides.sql
   mysql -h 127.0.0.1 -u root -p acore_world < data/sql/world/base/03_items.sql
   mysql -h 127.0.0.1 -u root -p acore_world < data/sql/world/base/04_creatures.sql
   mysql -h 127.0.0.1 -u root -p acore_world < data/sql/world/base/05_quests.sql
   mysql -h 127.0.0.1 -u root -p acore_world < data/sql/world/base/06_guards.sql
   mysql -h 127.0.0.1 -u root -p acore_world < data/sql/world/base/07_taming_spells.sql
   mysql -h 127.0.0.1 -u root -p acore_world < data/sql/world/base/08_pet_family.sql
   ```

   Windows admins can use HeidiSQL or the MySQL Command Line Client and run the
   same files in the same order.
4. Copy `client-patch/Patch-H.mpq` into the client's root `Data` folder. The MPQ
   is neutral-locale; do not copy it into locale-specific folders such as
   `Data\enUS\`.
5. Restart the worldserver, fully restart the client, and delete the client's
   `Cache/WDB` folder so the new items, quests, and page text are queried fresh.

## Verify

```sql
SELECT raceMask, classMask FROM acore_world.playercreateinfo
WHERE (raceMask, classMask) IN ((1,4),(16,4));
-- expect 2 rows: Human Hunter (1,4), Undead Hunter (16,4)

SELECT raceMask, classMask, skill FROM acore_world.playercreateinfo_skills
WHERE classMask = 4 AND skill IN (45, 46, 55, 173, 226);
-- expect Bows, Guns, 2H Swords for Human; Bows, Daggers, Crossbows for Undead

SELECT entry, name FROM acore_world.item_template WHERE entry BETWEEN 900000 AND 900011;
-- expect 6 Taming Rods, Etched Letter, Etched Scroll

SELECT entry, name FROM acore_world.creature_template WHERE entry BETWEEN 900000 AND 900008;
-- expect Fealora, Robert, Sida, Albert, Ariel, William, Diseased Black Bear,
-- tameable Decrepit Darkhound, tameable Cursed Darkhound

SELECT ID, LogTitle FROM acore_world.quest_template WHERE ID BETWEEN 900000 AND 900011;
-- expect 12 quests

-- mask values used by playercreateinfo tables: Human = 1, Undead = 16, Hunter = 4.
SELECT ID, SkillID, RaceMask, ClassMask FROM acore_world.skillraceclassinfo_dbc
WHERE ID BETWEEN 900000 AND 900004;
-- expect Bows (45), Daggers (173), Guns (46), 2H Swords (55), Axes (44)

SELECT ID, ClassID, DisplayInfoID FROM acore_world.item_dbc
WHERE ID BETWEEN 900000 AND 900011;
-- expect 8 rows

SELECT spell_id, ScriptName FROM acore_world.spell_script_names
WHERE ScriptName = 'spell_hun_taming_rod_aura';
-- expect spells 900100-900105

SELECT ID, Name_Lang_enUS FROM acore_world.spell_dbc
WHERE ID BETWEEN 900100 AND 900105 OR ID BETWEEN 900200 AND 900205;
-- expect six Taming Rod auras and six Taming the Beast final spells

SELECT MenuID, OptionID, OptionText, ActionPoiID FROM acore_world.gossip_menu_option
WHERE MenuID = 2848 AND OptionID = 1;
-- expect the Undercity Hunter guard option
```

Then log in with a new Human or Undead Hunter, confirm the character is created,
the starting weapon/ammo/quiver/armor are present, and the level-2 letter arrives
in the bags.

## Rollback

```bash
mysql -h 127.0.0.1 -u root -p acore_world < data/sql/uninstall.sql
```

Then remove `Patch-H.mpq` from the client's root `Data` folder, restart the
worldserver, fully restart the client, and clear `Cache/WDB`. Existing
Human/Undead Hunter characters are not deleted or converted by the module; only
new-character creation is removed.
