# mod-human-ud-hunters

An AzerothCore WotLK 3.3.5a module that makes **Human** and **Undead Hunters**
playable and gives them a complete Hunter onboarding chain.

## Status

Ready for release. The module includes:

- Server C++ scripts
- World database SQL
- A client-side `Patch-H.mpq`
- Docker-oriented installation instructions below

## Features

- Human `(1,3)` and Undead `(5,3)` Hunter character creation, using the normal
  starting locations, action bars, armor, weapons, ammo, and quiver/pouch.
- Human Guns and two-handed swords; Undead Crossbows and daggers.
- Etched Letter (Human) and Etched Scroll (Undead) readable class letters.
- New Hunter trainers, an Undercity pet trainer, and Dark Ranger Clea
  repurposed as a Hunter trainer.
- The Hunter's Path breadcrumb, a three-part Taming the Beast chain per race, and
  Training the Beast.
- Stormwind and Undercity guard class-trainer directions.
- Six custom Taming Rods with per-target spell data.
- A custom pet family for the Diseased Black Bear so its size and low-level
  abilities are correct.

## Requirements

- An AzerothCore WotLK 3.3.5a server checkout that uses the standard
  `docker compose` stack.
- Docker Engine or Docker Desktop with Compose v2.
- A 3.3.5a client.
- The server checkout must have `modules/` enabled. AzerothCore's default build
  uses `-DMODULES=static`.

The module does **not** require a `.conf` file and does **not** modify core C++
or core SQL.

## 1. Place the module

From the root of your AzerothCore checkout:

```bash
cd azerothcore-wotlk
git clone <your-module-repository-url> modules/mod-human-ud-hunters
```

The final path must be exactly:

```text
azerothcore-wotlk/
└── modules/
    └── mod-human-ud-hunters/
        ├── CMakeLists.txt
        ├── src/
        ├── data/
        └── client-patch/
```

The static module loader discovers the directory automatically. You do not need
to edit the core `CMakeLists.txt`.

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

- `src/tools/dbimport/Main.cpp` loads the module list from `AC_MODULES_LIST`.
- `src/server/database/Updater/UpdateFetcher.cpp` scans
  `modules/<module>/data/sql/<directory containing db-world>`.
- `apps/docker/Dockerfile` copies `modules/` into the `db-import` image.

This module intentionally uses the legacy/manual layout
`data/sql/world/base/`. That directory is **not** scanned by the automatic module
updater, so the import container does not apply these files. The manual step
below is required.

Keeping this SQL manual also lets it run **after**
`mod-individual-progression`; its action-bar and Undercity gossip rows must
override IPP's rows and cannot rely on automatic module ordering.

Apply the files in `data/sql/world/base/` in filename order. They are idempotent
and can be reapplied after a module update.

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

This disconnects players who are currently online. Check the boot log:

```bash
docker compose logs -f ac-worldserver
```

Wait for:

```text
World Initialized
```

## 5. Install the client patch

Copy the client patch from the module:

```text
modules/mod-human-ud-hunters/client-patch/Patch-H.mpq
```

into the client's `Data` folder:

```text
C:\Games\WOTLK\Data\Patch-H.mpq
```

On Linux/macOS:

```bash
cp modules/mod-human-ud-hunters/client-patch/Patch-H.mpq \
  "/path/to/World of Warcraft/Data/Patch-H.mpq"
```

Then delete the client's `Cache/WDB` folder:

```text
C:\Games\WOTLK\Cache\WDB
```

`Patch-H.mpq` contains the custom character-creation rows, items, skills,
starting outfits, taming spells, and the Diseased Bear pet family. It is
unsigned; that is normal for a custom 3.3.5a patch.

### If Human/Undead Hunter is still rejected

Some repacks load locale patches (`Data\enUS\patch-enUS.MPQ`) after root patch
letters. In that case, place a second copy at:

```text
C:\Games\WOTLK\Data\enUS\patch-enUS-H.mpq
```

Then fully exit and relaunch the client, and clear `Cache/WDB` again. A logout is
not enough; the client loads MPQs only at process startup.

## 6. Verify the installation

Check the core rows:

```bash
docker compose exec -T ac-database \
  mysql -uroot -ppassword acore_world -e "
    SELECT race, class FROM playercreateinfo WHERE (race,class) IN ((1,3),(5,3));
    SELECT entry, name FROM creature_template WHERE entry BETWEEN 900000 AND 900006;
    SELECT ID, LogTitle FROM quest_template WHERE ID BETWEEN 900000 AND 900011;
  "
```

Then create a new Human or Undead Hunter and check:

- The combination is selectable.
- Human starts with Battleworn Claymore and no dagger skill.
- Undead starts with Worn Dagger.
- The level-2 Etched Letter/Scroll arrives.
- The trainers and Taming chain work.
- The Diseased Black Bear is normal-sized and only learns Growl at level 9.

## Updating the module

```bash
cd modules/mod-human-ud-hunters
git pull

cd ../..
docker compose build ac-worldserver
docker compose up -d

# Reapply the SQL after backing up the world database
for sql in modules/mod-human-ud-hunters/data/sql/world/base/*.sql; do
  docker compose exec -T ac-database \
    mysql -uroot -ppassword acore_world < "$sql"
done

docker compose restart ac-worldserver
```

Replace `client-patch/Patch-H.mpq` in the client and clear `Cache/WDB` whenever
the patch changes.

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

## Troubleshooting

### `Table 'acore_world.…' doesn't exist`

`ac-db-import` has not finished or failed. Check:

```bash
docker compose ps -a
docker compose logs ac-db-import
```

Wait for `Exited (0)`, then apply the module SQL.

### `Unknown column …`

Your AzerothCore database schema is older than the source checkout. Update the
Docker stack/database before adding the module.

### The module is not loaded

Check the worldserver build output for:

```text
mod-human-ud-hunters
```

Then rebuild:

```bash
docker compose build --no-cache ac-worldserver
docker compose up -d
```

### SQL commands cannot connect

Use the same root password as the compose stack. The default is `password`; if
you set `DOCKER_DB_ROOT_PASSWORD`, use that value.

### Character creation still rejects the combination

See “If Human/Undead Hunter is still rejected” above. Make sure the client was
fully restarted, not just logged out.

### Taming Rod text is still the old Plainstrider text

The updated `Patch-H.mpq` is not loaded. Replace the client patch and clear
`Cache/WDB`.

## Layout

```text
src/                 C++ scripts and module loader
data/sql/            module install, verify, and uninstall SQL
client-patch/        DBC patch, build script, and Patch-H.mpq
docs/                data notes and reference material
```

## Design notes

- [data/sql/README.md](data/sql/README.md) — SQL details, snapshot/rollback, verification.
- [client-patch/README.md](client-patch/README.md) — Patch-H contents and rebuild steps.
- [docs/data-notes.md](docs/data-notes.md) — live-DB reference data.

## License

GNU Affero General Public License v3.0, inherited from AzerothCore. See
<https://www.gnu.org/licenses/agpl-3.0.html>.
