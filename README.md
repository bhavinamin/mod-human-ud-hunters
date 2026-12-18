# mod-human-ud-hunters

An AzerothCore WotLK 3.3.5a module that allows the creation of Human and Undead hunters. Module includes class trainers and taming quests for both races.

Compatibility updates have been made for the mod-playerbots AzerothCore fork: <https://github.com/mod-playerbots/azerothcore-wotlk>.

<img src="https://i.postimg.cc/90SZfGQd/Wo-WScrn-Shot-120926-115744.jpg" width="500"/>
<img src="https://i.postimg.cc/6q1LGkY6/Wo-WScrn-Shot-120926-120017.jpg" width="500" />


>*AI Disclaimer*: This module was developed with the assistance of AI, it would not be possible for me to do so at such speed without it. I have tried to review and test the code
>and in-game behavior to the best of my ability to ensure that your experience feels as "hand-coded" as possible. I believe in responsible use of AI that includes the following tenets: 
>
>- ReadMes are actually humanely readable and easy to follow
>- In-game flavor text, lore, and gossip have a human touch and are hand-crafted
>- In-game core functionality and behaviors are tested/reviewed. 
>
> This does not mean bugs won't exist, it means I will review them and try to understand their behaviors instead of blindly throwing them into an AI. 


---
## Features



- Humans and Undead have the Hunter class selectable on character creation. 
- Humans start with profieciency in guns and two-handed swords, Forsaken start with crossbows and daggers.
- Level 2 quests "Etched Letter" (Human) and "Etched Scroll" (Undead) have been added in line with other race starts, the letters are readable and are handed in to the starting zone trainers. 
  - Fealora Featherwind has arrived to Northshire Abbey to recruit new hunters. 
  - Albert Camus is residing in Deathknell. 
- The Hunter's Path breadcrumb is available to hunters at level 10, it is offered by tainers in Stormwind and Undercity. 
  - Dark Ranger Clea, while not enthusiastic about pets, has heard of a trainer in Brill who can help you tame your pet. 
  - Sida Woolfred notes that his hunting buddy frequents the Goldshire Inn and is adept at taming the wild.
  - Can't find these trainers? Ask a guard! Guards have been updated to have their gossip point you to the new trainers. 
- Each race has 3 tame quests with their own specific taming rods and target animals, in line with the other race hunter quests. 
- After getting your first pet, you may have to train it! Or untrain it. Pet trainers have been added to both cities along with a quest to lead you to them. 

## Requirements

- An AzerothCore WotLK 3.3.5a server with a modules folder.
- Compatible with the mod-playerbots AzerothCore fork: <https://github.com/mod-playerbots/azerothcore-wotlk>.


The module does **not** come with a configuration file. 

---
## Installation 
### 1. Place the module

From the root of your AzerothCore checkout:

```bash
cd azerothcore-wotlk
git clone https://github.com/bhavinamin/mod-human-ud-hunters.git modules/mod-human-ud-hunters
```

The final path must be exactly:

```text
azerothcore-wotlk/
└── modules/
    └── mod-human-ud-hunters/
        ├── README.md
        ├── src/
        ├── data/
        └── client-patch/
```



## 2. Build and start the Docker stack

The module is compiled into the worldserver image, so a plain container restart
is not enough after adding or changing C++ code.

```bash
docker compose build ac-worldserver
docker compose up -d
```

If you are starting from scratch, this also creates the database and runs the
`ac-db-import` service. Wait until the import finishes before applying module SQL:

```bash
docker compose ps -a
```

`ac-db-import` should show `Exited (0)`. If it failed:

```bash
docker compose logs ac-db-import
```

> `ac-db-import` imports only AzerothCore's core SQL. Module SQL is never applied
> automatically.

## 3. Apply the module SQL

### Does AzerothCore auto-apply module SQL?

AzerothCore's `ac-db-import` service **can** auto-apply module SQL, but only when
the module keeps its database files under a directory such as
`data/sql/db-world/`. The Docker import image must also be rebuilt so that it
contains the module's files. The relevant code is:



This module intentionally uses the legacy/manual layout
`data/sql/world/base/`. That directory is **not** scanned by the automatic module
updater, so the import container does not apply these files. The manual step
below is required.

Keeping this SQL manual also lets it run **after**
`mod-individual-progression`; its action-bar and Undercity gossip rows must
override IPP's rows and cannot rely on automatic module ordering.

Apply the files in `data/sql/world/base/` in filename order. 

**Important:** if you use `mod-individual-progression`, apply its SQL first.
`mod-individual-progression` rewrites `playercreateinfo_action` and the Undercity
gossip menus, and this module's SQL must run afterwards. If IPP is already
installed, simply run the module SQL after it.

### Linux / macOS / Git Bash

```bash
cd azerothcore-wotlk

DB_PASSWORD="${DOCKER_DB_ROOT_PASSWORD:-password}"

for sql in modules/mod-human-ud-hunters/data/sql/world/base/*.sql; do
  echo "Applying $(basename "$sql")"
  docker compose exec -T ac-database \
    mysql -uroot -p"$DB_PASSWORD" acore_world < "$sql"
done
```

### Windows PowerShell

```powershell
cd C:\path\to\azerothcore-wotlk

$dbPassword = if ($env:DOCKER_DB_ROOT_PASSWORD) {
  $env:DOCKER_DB_ROOT_PASSWORD
} else {
  'password'
}

Get-ChildItem .\modules\mod-human-ud-hunters\data\sql\world\base\*.sql |
  Sort-Object Name |
  ForEach-Object {
    Write-Host "Applying $($_.Name)"
    Get-Content $_.FullName -Raw |
      docker compose exec -T ac-database `
        mysql -uroot "-p$dbPassword" acore_world
  }
```

The files applied are:

| File | Contents |
| --- | --- |
| `01_playercreateinfo.sql` | Creation rows, action bars, skills, starting items |
| `02_dbc_overrides.sql` | Server `item_dbc` and `skillraceclassinfo_dbc` rows |
| `03_items.sql` | Taming Rods, Etched Letter/Scroll, page text |
| `04_creatures.sql` | Trainers, bear/darkhound changes, spawns, trainer links |
| `05_quests.sql` | Quest chain, text, links, spell-script names |
| `06_guards.sql` | Stormwind/Undercity guard dialogue and map markers |
| `07_taming_spells.sql` | Server-side custom taming spell rows |
| `08_pet_family.sql` | Custom Diseased Bear pet family |

If your root password is not the compose default, replace `password` with your
`DOCKER_DB_ROOT_PASSWORD` value.

## 4. Restart the worldserver

Quest, creature, item, DBC-override, and gossip changes are loaded at worldserver
startup:

```bash
docker compose restart ac-worldserver
```



## 5. Install the client patch

Copy the client patch from the module:

```text
modules/mod-human-ud-hunters/client-patch/Patch-H.mpq
```

into the client's root `Data` folder:

```text
C:\{WoTLK Installation Folder}\Data\Patch-H.mpq
```

On Linux/macOS:

```bash
cp modules/mod-human-ud-hunters/client-patch/Patch-H.mpq \
  "/path/to/World of Warcraft/Data/Patch-H.mpq"
```

`Patch-H.mpq` contains the custom character-creation rows, items, skills,
starting outfits, taming spells, and the Diseased Bear pet family. It is a
neutral-locale MPQ, so it does **not** need to be copied into locale-specific
folders such as `Data\enUS\`. It is unsigned; that is normal for a custom 3.3.5a
patch.

### If Human/Undead Hunter is still rejected

Another custom patch may be loading after `Patch-H.mpq` and overriding its DBC
rows. Rename the copy in the root `Data` folder to a later unused patch letter,
for example:

```text
C:\Games\WOTLK\Data\patch-Z.mpq
```

Do not place a second copy in `Data\enUS\` or another locale directory for this
neutral patch. Fully exit and relaunch the client, and clear `Cache/WDB` again. A
logout is not enough; the client loads MPQs only at process startup.

---
## Uninstall

1. Apply the uninstall SQL:

   ```bash
   docker compose exec -T ac-database \
     mysql -uroot -ppassword acore_world \
     < modules/mod-human-ud-hunters/data/sql/uninstall.sql
   ```

2. Remove `Patch-H.mpq` from the client's `Data` folder and clear `Cache/WDB`.
3. Remove the module directory:
   ```bash
   rm -rf modules/mod-human-ud-hunters
   ```
4. Rebuild the worldserver image without the module:
   ```bash
   docker compose build ac-worldserver
   docker compose up -d
   ```

The uninstall SQL removes the module's rows and restores the NPCs the module
repurposed. It does not delete existing characters.

---

## Design notes

- [data/sql/README.md](data/sql/README.md) — SQL details, snapshot/rollback, verification.
- [client-patch/README.md](client-patch/README.md) — Patch-H contents and installation.

## License

GNU Affero General Public License v3.0, inherited from AzerothCore. See
<https://www.gnu.org/licenses/agpl-3.0.html>.
