# Data notes — human / undead hunters

Onboarding research for `mod-human-ud-hunters`. Read-only evidence from the live
reference DB. No feature SQL was written or applied.

- **Source:** `acore_world` @ `127.0.0.1:3306`, queried 2026-12-03 with
  `python .agents/tools/db.py query "..." --db acore_world` (read-only; no
  `--allow-write`).
- **Scope:** what a Human (race 1) / Undead (race 5) Hunter (class 3) needs.
- **Status:** evidence for onboarding. `spec.md` is still a draft, so every
  "needed rows" statement is a dependency map, not an approved design.
- **UNVERIFIED** marks anything this DB could not prove.

## 0. Headline findings

| # | Finding | Evidence |
| --- | --- | --- |
| H-1 | **(5,3) does not exist.** Undead cannot be Hunters in this 3.3.5a schema. | §1.1, 0 rows |
| H-2 | **(1,3) does not exist either.** Human cannot be Hunters. `spec.md` §2 says "Human already has it" — that is **wrong** for 3.3.5a. | §1.2, 7 Hunter rows, races 1 and 5 absent |
| H-3 | Hunter is race/class-gated server-side by `playercreateinfo`; without a row, `Player::Create` refuses the combo. | `Player.cpp:499-505` |
| H-4 | `npc_trainer` is **dead data**; the core loads `trainer_spell`. | `ObjectMgr.cpp:10006`, no `npc_trainer` string in `src/` |
| H-5 | Races 1 and 5 have **no ranged-weapon skill** in `playercreateinfo_skills`, so a new Hunter would lack Bows/Guns/Crossbows. | §1.5 |
| H-6 | Whether a client DBC patch is required is **not provable from this DB**. | §5 |

## 1. `playercreateinfo` — race/class gate

### 1.1 Does (5,3) exist?

```sql
SELECT race, class, map, zone, position_x, position_y, position_z, orientation
FROM acore_world.playercreateinfo
WHERE race IN (1,5) AND class = 3 ORDER BY race;
```

Result: **0 rows**. Undead Hunter does not exist.

### 1.2 All Hunter (class 3) combinations

```sql
SELECT race, class, map, position_x, position_y, position_z
FROM acore_world.playercreateinfo WHERE class = 3 ORDER BY race;
```

Result — 7 rows, and **neither race 1 nor race 5 is present**:

| race | class | map | position_x | position_y | position_z |
| --- | --- | --- | --- | --- | --- |
| 2 | 3 | 1 | -618.518 | -4251.67 | 38.718 |
| 3 | 3 | 0 | -6240.32 | 331.033 | 382.758 |
| 4 | 3 | 1 | 10311.3 | 832.463 | 1326.41 |
| 6 | 3 | 1 | -2917.58 | -257.98 | 52.9968 |
| 8 | 3 | 1 | -618.518 | -4251.67 | 38.718 |
| 10 | 3 | 530 | 10349.6 | -6357.29 | 33.4026 |
| 11 | 3 | 530 | -3961.64 | -13931.2 | 100.615 |

This is the WotLK Hunter roster (Night Elf, Dwarf, Draenei, Orc, Tauren, Troll,
Blood Elf). "Human/Undead Hunter" is a Cataclysm combination, so the feature must
**create both (1,3) and (5,3)** from scratch.

### 1.3 Existing Human and Undead combinations

```sql
SELECT race, class, map, zone, position_x, position_y, position_z, orientation
FROM acore_world.playercreateinfo WHERE race IN (1,5) ORDER BY race, class;
```

Result — 13 rows:

| race | class | map | zone | position_x | position_y | position_z | orientation |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1 | 0 | 12 | -8949.95 | -132.493 | 83.5312 | 0.0 |
| 1 | 2 | 0 | 12 | -8949.95 | -132.493 | 83.5312 | 0.0 |
| 1 | 4 | 0 | 12 | -8949.95 | -132.493 | 83.5312 | 0.0 |
| 1 | 5 | 0 | 12 | -8949.95 | -132.493 | 83.5312 | 0.0 |
| 1 | 6 | 609 | 4298 | 2355.84 | -5664.77 | 426.028 | 3.65997 |
| 1 | 8 | 0 | 12 | -8949.95 | -132.493 | 83.5312 | 0.0 |
| 1 | 9 | 0 | 12 | -8949.95 | -132.493 | 83.5312 | 0.0 |
| 5 | 1 | 0 | 85 | 1676.71 | 1678.31 | 121.67 | 2.70526 |
| 5 | 4 | 0 | 85 | 1676.71 | 1678.31 | 121.67 | 2.70526 |
| 5 | 5 | 0 | 85 | 1676.71 | 1678.31 | 121.67 | 2.70526 |
| 5 | 6 | 609 | 4298 | 2356.21 | -5662.21 | 426.026 | 3.65997 |
| 5 | 8 | 0 | 85 | 1676.71 | 1678.31 | 121.67 | 2.70526 |
| 5 | 9 | 0 | 85 | 1676.71 | 1678.31 | 121.67 | 2.70526 |

So the race-appropriate start for a new combo is already known: race 1 → map 0,
zone 12; race 5 → map 0, zone 85. A new row would copy the race's existing
position (no new geometry needed).

`playercreateinfo` is keyed `PRIMARY KEY (race, class)` (`describe playercreateinfo`).

### 1.4 `playercreateinfo_*` inventory and what a new combo needs

```sql
SHOW TABLES FROM acore_world LIKE 'playercreateinfo%';
```

Result — 6 tables (note: **no** `playercreateinfo_spells`; the skill catalog's name
is stale for this schema):

| Table | Key / mask columns | Rows now | Needed for a new (1,3) or (5,3)? |
| --- | --- | --- | --- |
| `playercreateinfo` | `race`,`class` (PK) | 62 | **YES — 1 row per combo.** Without it, `Player::Create` refuses (H-3). |
| `playercreateinfo_action` | `race`,`class`,`button` (PK) | — | **YES — rows per combo.** Keyed by explicit race/class, not a mask. |
| `playercreateinfo_skills` | `raceMask`,`classMask`,`skill` (PK) | 12 relevant | **No** for the 3 Hunter talent trees (rows are `raceMask=0`). **Gap:** no ranged-weapon row for races 1/5 — see §1.5. |
| `playercreateinfo_cast_spell` | `raceMask`,`classMask` | 2 (total) | No. Only Warrior stance + DK presence exist; no Hunter rows for any race. |
| `playercreateinfo_item` | `race`,`class`,`itemid` (PK) | 1 (junk `0/6`) | No. Effectively empty; starting gear is not DB-driven here. |
| `playercreateinfo_spell_custom` | `racemask`,`classmask`,`Spell` | 0 | No. Empty table. |

`playercreateinfo_action` for Hunters (existing pattern, buttons 0..3):

```sql
SELECT race, class, button, action, type
FROM acore_world.playercreateinfo_action WHERE class = 3 ORDER BY race, button;
```

| race | buttons | action values |
| --- | --- | --- |
| 2, 4, 6, 8, 10, 11 | 0,1,2,3 | 6603 (Attack), 2973 (Throw), 75 (Auto Shot), racial |
| 3 | 0,1,2,3,4 | 6603, 2973, 75, 20594, 2481 |

The race-specific last button is the racial. For reference the Human racial action
is `59752` (Every Man for Himself, from `(1,1)` button 82) and the Undead racial is
`20577` (Cannibalize, from `(5,1)` button 74).

**Anomaly (needs a decision):** Warrior rows share buttons `72` and `73`; the
racial follows at `74` (`82` for Humans), `84` and `96` are extra Attack rows,
and some races add `75`, while every other class uses `0..11`. A new Hunter
should follow the Hunter `0..3` pattern, but the mixed numbering is not
explained by this data — do not invent a layout without `spec.md` guidance.

### 1.5 Skill-mask gap (H-5)

`playercreateinfo_skills` is mask-based (`1 << (id-1)`), so nothing is
per-combo. Hunter-relevant rows:

```sql
SELECT raceMask, classMask, skill, `rank`, `comment`
FROM acore_world.playercreateinfo_skills WHERE (classMask & 4) <> 0 ORDER BY raceMask, skill;
```

| raceMask | classMask | skill | comment |
| --- | --- | --- | --- |
| 0 | 4 | 50 | Hunter - Beast Mastery |
| 0 | 4 | 51 | Hunter - Survival |
| 0 | 4 | 163 | Hunter - Marksmanship |
| 36 | 4 | 46 | Guns |
| 650 | 4 | 45 | Bows |
| 1024 | 4 | 226 | Crossbows |

Decode: raceMask 36 = races 3+6 (Dwarf, Tauren → Guns); 650 = races 2+4+8+10
(Orc, Night Elf, Troll, Blood Elf → Bows); 1024 = race 11 (Draenei → Crossbows).

**Human (bit 1) and Undead (bit 16) appear in none of these**, so a new (1,3)/(5,3)
Hunter would start with no ranged weapon skill line. Adding a row is a design
choice (Guns vs Bows vs Crossbows) — this is a `spec.md` question, not a fact.

Race-only rows already exist and are unaffected: `raceMask=1 classMask=0 skill 754
"Human - Racial"`, `raceMask=16 classMask=0 skills 220 "Undead - Racial"` and `673
"Language: Forsaken"`.

## 2. Hunter trainers

### 2.1 The `trainer` rows involved

```sql
SELECT Id, Type, Requirement, Greeting FROM acore_world.trainer WHERE Requirement = 3;
```

| Id | Type | Requirement | Greeting | Spells in `trainer_spell` | ReqLevel span |
| --- | --- | --- | --- | --- | --- |
| 7 | 0 | 3 | Hello, hunter!  Ready for some training? | 172 | 2–80 |
| 8 | 0 | 3 | Hello, hunter!  Ready for some training? | 5 | 2–6 |

`Type 0` = class trainer; `Requirement` = class id (3 = Hunter).

**Trainer 8 is the low-level starter set** (5 spells: 1494, 1978, 13163, 1130,
3044 at ReqLevel 2–6) and is reused by 6 creatures. **Trainer 7 is the full
1–80 set** and is reused by 34 creatures.

### 2.2 Exemplar creatures (3 hunters)

```sql
SELECT cdt.CreatureId, cdt.TrainerId, ct.name, ct.subname, ct.minlevel, ct.maxlevel
FROM acore_world.creature_default_trainer cdt
JOIN acore_world.creature_template ct ON ct.entry = cdt.CreatureId
WHERE cdt.TrainerId IN (7,8) ORDER BY cdt.CreatureId;
```

40 rows. Chosen exemplars:

| Role | `creature_template.entry` | name | subname | level | trainer | `creature.guid` | map | display id |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| low-level starter | **895** | Thorgas Grimson | Hunter Trainer | 5 | **8** | **407** | 0 | 3395 |
| mid-level full | **1231** | Grif Wildheart | Hunter Trainer | 8–9 | **7** | **222** | 0 | 3558 |
| low-level starter (2nd) | **3061** | Lanka Farshot | Hunter Trainer | 11 | **8** | **26899** | 1 | 3810 |

### 2.3 Exact rows and joins

| Table | Key columns | Row for 895 | Row for 1231 | Row for 3061 |
| --- | --- | --- | --- | --- |
| `creature_template` | `entry` PK | 895: faction 55, npcflag **51**, gossip_menu_id 4675, unit_class 1, flags_extra 2, VerifiedBuild 12340 | 1231 | 3061 |
| `creature_template_model` | (`CreatureID`,`Idx`) PK | 895 / 0 / **3395** / scale 1.0 / prob 1.0 | 1231 / 0 / 3558 / 1.0 / 1.0 | 3061 / 0 / 3810 / 1.0 / 1.0 |
| `creature` | `guid` PK, `id` → template entry | guid 407, id 895, map 0, equipment_id 1, spawnMask 1, phaseMask 1 | guid 222, id 1231, map 0 | guid 26899, id 3061, map 1 |
| `creature_default_trainer` | `CreatureId` PK, `TrainerId` | 895 → 8 | 1231 → 7 | 3061 → 8 |
| `trainer` | `Id` PK | 8 (Hunter, 5 spells) | 7 (Hunter, 172 spells) | 8 |
| `trainer_spell` | (`TrainerId`,`SpellId`) PK | TrainerId 8 rows | TrainerId 7 rows | TrainerId 8 rows |
| `creature_equip_template` | (`CreatureID`,`ID`) PK | 895/1, ItemID3 **2552** ("Monster - Gun") | 1231/1, ItemID3 2552 | 3061/1, ItemID3 **14642** ("Monster - Gun, Tauren Feathers Silver") |
| `creature_addon` | `guid` PK | 1 row among the three guids (not individually resolved) | — | — |
| `smart_scripts` | (`entryorguid`,`source_type`) | **0 rows** for 895/1231/3061 | — | — |

Join chain:

```
creature.id            -> creature_template.entry
creature_template.entry-> creature_template_model.CreatureID      (Idx = 0)
creature_template.entry-> creature_default_trainer.CreatureId
creature_default_trainer.TrainerId -> trainer.Id
trainer.Id             -> trainer_spell.TrainerId
creature.equipment_id  -> creature_equip_template.ID  (with CreatureID = template entry)
```

Notes from the observed rows:

- `creature.npcflag` is **0** on the spawn while `creature_template.npcflag` is
  **51** (gossip + questgiver + trainer) — the spawn does not override it.
- `creature.zoneId` / `areaId` are **0** on all sampled spawns, so a spawn's zone
  cannot be read from `creature`; it must come from coordinates.
- `areatable_dbc` is **empty** (0 rows), so zone *names* are not DB-verifiable.
  Zone ids 12 and 85 come from `playercreateinfo.zone`; their names are
  **UNVERIFIED** in this database.
- The low-level starter pattern is: new `creature_template` + one
  `creature_template_model` row + one `creature` spawn + one
  `creature_default_trainer` row pointing at **existing TrainerId 8**. No new
  `trainer` or `trainer_spell` rows are needed unless the module teaches a custom
  spell.

### 2.4 Which trainer-spell table is live

```sql
SHOW TABLES FROM acore_world LIKE '%train%';
```

Result: `creature_default_trainer`, `npc_trainer`, `trainer`, `trainer_locale`,
`trainer_spell`.

- `src/server/game/Globals/ObjectMgr.cpp:10006` queries **`trainer_spell`**
  (`SELECT TrainerId, SpellId, MoneyCost, ReqSkillLine, ReqSkillRank, ReqAbility1,
  ReqAbility2, ReqAbility3, ReqLevel FROM trainer_spell`).
- `grep npc_trainer src/**/*.cpp` → **no matches**. `npc_trainer` is legacy and
  must not be used.
- `trainer.Id` range 1–126; `trainer_spell.TrainerId` range 1–126; both 126 rows.

## 3. Free ID ranges

### 3.1 `creature_template.entry`

```sql
SELECT MIN(entry) AS min_entry, MAX(entry) AS max_entry, COUNT(*) AS n
FROM acore_world.creature_template;
-- 1 | 182772 | 29945

SELECT COUNT(*) AS n FROM acore_world.creature_template
WHERE entry BETWEEN 900000 AND 901000;                         -- 0
SELECT COUNT(*) AS n FROM acore_world.creature_template
WHERE entry >= 900000;                                         -- 0
```

**Free range: `900000`–`901000`** (0 rows in the block; no entry ≥ 900000 exists at
all, so the whole 900000+ band is unused). Max existing entry is 182772.

### 3.2 `creature.guid`

```sql
SELECT MIN(guid) AS min_guid, MAX(guid) AS max_guid, COUNT(*) AS n
FROM acore_world.creature;
-- 1 | 5300678 | 150165

SELECT COUNT(*) AS n FROM acore_world.creature
WHERE guid BETWEEN 9000000 AND 9000099;                        -- 0
SELECT COUNT(*) AS n FROM acore_world.creature
WHERE guid >= 9000000;                                         -- 0
```

**Free range: `9000000`–`9000099`** (0 rows; max existing guid 5,300,678). Must
still be `NOT IN`-checked in the module SQL before insert, because another module
could allocate the same band. `creature.guid` is `auto_increment`, so explicit
GUIDs are legal but will advance the counter.

### 3.3 Quest and trainer ranges (for later)

```sql
SELECT MIN(ID), MAX(ID), COUNT(*) FROM acore_world.quest_template;
-- 1 | 26034 | 9464
SELECT COUNT(*) FROM acore_world.quest_template WHERE ID BETWEEN 900000 AND 900099;  -- 0
```

**Free quest range: `900000`–`900099`.** Trainer `Id` max is 126 (§2.4); reuse
TrainerId 8, or if a new trainer is required, its Id must be checked with the
same `MIN`/`MAX` + `NOT IN` proof before allocation.

## 4. Quest data (class/race quest)

### 4.1 Exemplar: 6061 "Taming the Beast" (Hunter class quest)

Chosen because it is a real Hunter-only class quest with all text tables
populated. `quest_template_addon.AllowableClasses = 4` (bit for class 3).

```sql
SELECT ID, QuestLevel, MinLevel, AllowableRaces, LogTitle, RequiredItemId1,
       RequiredItemCount1
FROM acore_world.quest_template WHERE ID BETWEEN 6061 AND 6075 ORDER BY ID;
```

| ID | QuestLevel | MinLevel | AllowableRaces | LogTitle | RequiredItemId1 |
| --- | --- | --- | --- | --- | --- |
| 6061 | -1 | 10 | 32 | Taming the Beast | 15914 |
| 6062 | -1 | 10 | 130 | Taming the Beast | 15917 |
| 6063 | -1 | 10 | 8 | Taming the Beast | 15921 |
| 6064 | -1 | 10 | 4 | Taming the Beast | 15911 |
| 6065–6075 | -1 | 10 | 32 / 130 / 8 / 4 | The Hunter's Path | 0 |

`AllowableRaces` is a race bitmask on `quest_template` (race 1 = bit 1, race 5 =
bit 16). `AllowableClasses` lives on `quest_template_addon`.

```sql
SELECT ID, AllowableClasses, PrevQuestID, NextQuestID, ExclusiveGroup, SpecialFlags
FROM acore_world.quest_template_addon WHERE ID IN (6061,6065,6066);
-- 6061 | 4 | 0 | 0 | 0    | 2
-- 6065 | 4 | 0 | 0 | 6065 | 0
-- 6066 | 4 | 0 | 0 | 6065 | 0
```

### 4.2 Row counts for the exemplar

```sql
SELECT (SELECT COUNT(*) FROM acore_world.quest_template        WHERE ID=6061) AS tpl,
       (SELECT COUNT(*) FROM acore_world.quest_template_addon  WHERE ID=6061) AS addon,
       (SELECT COUNT(*) FROM acore_world.quest_details         WHERE ID=6061) AS details,
       (SELECT COUNT(*) FROM acore_world.quest_offer_reward    WHERE ID=6061) AS offer_reward,
       (SELECT COUNT(*) FROM acore_world.quest_request_items   WHERE ID=6061) AS request_items,
       (SELECT COUNT(*) FROM acore_world.quest_poi             WHERE QuestID=6061) AS poi,
       (SELECT COUNT(*) FROM acore_world.quest_poi_points      WHERE QuestID=6061) AS poi_points;
-- 1 | 1 | 1 | 1 | 1 | 6 | 31

SELECT qs.id, ct.name, ct.subname FROM acore_world.creature_queststarter qs
JOIN acore_world.creature_template ct ON ct.entry = qs.id WHERE qs.quest = 6061;
-- 3065 | Yaw Sharpmane | Hunter Trainer
```

### 4.3 Minimum set of rows for a new quest

| # | Table | Required? | Why (from exemplar) |
| --- | --- | --- | --- |
| 1 | `quest_template` | **must** | The quest row: level, text columns, objectives (`RequiredNpcOrGo1..4`, `RequiredItemId1..6`), rewards, `AllowableRaces`. |
| 2 | `quest_template_addon` | **must** | Class/race gate (`AllowableClasses`), `PrevQuestID`/`NextQuestID`, `SpecialFlags`. |
| 3 | `quest_details` | **must** | Details text + `Emote1` (exemplar has Emote1 = 1). |
| 4 | `quest_offer_reward` | **must** | Reward text. |
| 5 | `quest_request_items` | should | Progress text (exemplar has it). |
| 6 | `creature_queststarter` (or `gameobject_queststarter`) | **must** | Who offers the quest (exemplar: creature 3065). |
| 7 | `creature_questender` (or `gameobject_questender`) | **must** | Who completes it. |
| 8 | `quest_poi` + `quest_poi_points` | optional | Map markers (exemplar: 6 + 31 rows). |

There is **no `quest_objectives` table** in this schema — objectives are columns
on `quest_template`. Locale tables (`quest_template_locale`,
`quest_offer_reward_locale`, …) are optional and only needed if `spec.md` asks for
non-English text.

## 5. Client-side signal — OPEN QUESTION

**Proven server-side gate:** `src/server/game/Entities/Player/Player.cpp:499-505`

```cpp
PlayerInfo const* info = sObjectMgr->GetPlayerInfo(createInfo->Race, createInfo->Class);
if (!info)
{
    LOG_ERROR("entities.player", "Player::Create: Possible hacking-attempt: ... invalid race/class pair ...");
    return false;
}
```

So with a `playercreateinfo` row the **server** accepts the combo. A `playercreateinfo`
row alone is necessary.

**Not proven:** whether the 3.3.5a **client** character-creation screen will offer
Human/Undead Hunter, or whether the client needs a DBC patch (`ChrRaces` class
mask and/or `CharBaseInfo`). Evidence that this cannot be settled from this DB:

```sql
SHOW TABLES FROM acore_world LIKE '%chrraces%';   -- chrraces_dbc exists
SELECT COUNT(*) FROM acore_world.chrraces_dbc;    -- 0 rows
SHOW TABLES FROM acore_world LIKE '%charbase%';   -- 0 tables
```

The server-side DBC tables are empty, and the creation-screen enumeration is
client-side. **Mark as OPEN QUESTION for `spec.md`** (it already lists it as
blocking question 2). Do not claim the patch is or is not required until it is
tested on a real 3.3.5a client.

Related **UNVERIFIED** item: `playercreateinfo_item` is effectively empty, so this
schema does not grant starting gear. Whether a new combo spawns with a ranged
weapon (client `CharStartOutfit.dbc` behaviour) was not tested.

## 6. Verification queries and expected results

| Claim | Query | Expected |
| --- | --- | --- |
| (5,3) absent | `SELECT COUNT(*) FROM acore_world.playercreateinfo WHERE race=5 AND class=3;` | `0` |
| (1,3) absent | `SELECT COUNT(*) FROM acore_world.playercreateinfo WHERE race=1 AND class=3;` | `0` |
| Hunter is 7 races | `SELECT race FROM acore_world.playercreateinfo WHERE class=3 ORDER BY race;` | `2,3,4,6,8,10,11` |
| Human start | `SELECT map,zone,position_x,position_y,position_z,orientation FROM acore_world.playercreateinfo WHERE race=1 AND class=1;` | `0,12,-8949.95,-132.493,83.5312,0` |
| Undead start | same for `race=5 AND class=1` | `0,85,1676.71,1678.31,121.67,2.70526` |
| Hunter trainer rows | `SELECT Id FROM acore_world.trainer WHERE Requirement=3;` | `7,8` |
| Trainer 8 linked creatures | `SELECT COUNT(*) FROM acore_world.creature_default_trainer WHERE TrainerId=8;` | `6` |
| Trainer 7 linked creatures | `SELECT COUNT(*) FROM acore_world.creature_default_trainer WHERE TrainerId=7;` | `34` |
| Exemplar 895 graph resolves | `SELECT ct.entry, ctm.CreatureDisplayID, c.guid, cdt.TrainerId FROM acore_world.creature_template ct JOIN acore_world.creature_template_model ctm ON ctm.CreatureID=ct.entry JOIN acore_world.creature c ON c.id=ct.entry JOIN acore_world.creature_default_trainer cdt ON cdt.CreatureId=ct.entry WHERE ct.entry=895;` | `895 \| 3395 \| 407 \| 8` |
| `trainer_spell` is live | `SHOW COLUMNS FROM acore_world.trainer_spell;` + `ObjectMgr.cpp:10006` | columns `TrainerId,SpellId,MoneyCost,ReqSkillLine,ReqSkillRank,ReqAbility1..3,ReqLevel,VerifiedBuild` |
| Entry range free | `SELECT COUNT(*) FROM acore_world.creature_template WHERE entry BETWEEN 900000 AND 901000;` | `0` |
| GUID range free | `SELECT COUNT(*) FROM acore_world.creature WHERE guid BETWEEN 9000000 AND 9000099;` | `0` |
| Quest range free | `SELECT COUNT(*) FROM acore_world.quest_template WHERE ID BETWEEN 900000 AND 900099;` | `0` |
| Quest exemplar complete | §4.2 aggregate query | `1,1,1,1,1,6,31` |
| Quest offered by 3065 | §4.2 join | `3065 \| Yaw Sharpmane \| Hunter Trainer` |

## 7. Blocking questions for `spec.md`

1. **Correct the premise.** `spec.md` §2 says "Human already has it"; the DB shows
   **neither** Human nor Undead has Hunter in 3.3.5a. Is the feature both (1,3)
   and (5,3), or only Undead?
2. **Client patch.** Is a DBC patch acceptable? §5 cannot answer whether one is
   required. Without a test on a 3.3.5a client this stays unknown.
3. **Ranged-weapon skill** for the new combos (Guns / Bows / Crossbows, or none)?
   Races 1 and 5 are absent from every ranged-skill mask (§1.5).
4. **Starting action bar layout** — the Hunter `0..3` pattern, or the Warrior
   `72..96` pattern? The DB contains both and does not explain why (§1.4).
5. **New trainer NPCs or reuse?** Reusing TrainerId 8 (levels 2–6) avoids new
   `trainer`/`trainer_spell` rows; a new custom trainer means allocating a free
   `trainer.Id` above 126.
6. **Existing characters.** `spec.md` Q3: should existing Undead characters be able
   to become Hunters? That is not a data question alone — `playercreateinfo` only
   affects new character creation.
