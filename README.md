# mod-human-ud-hunters

An AzerothCore WotLK 3.3.5a module that makes Human and Undead Hunters playable
and gives them their own Hunter onboarding chain.

## Status

Implemented. Requires the client-side `client-patch/Patch-H.mpq` and the SQL in
`data/sql/world/base/`.

## Features

- Human `(1,3)` and Undead `(5,3)` Hunter character creation with the normal
  starting positions, action bars, armor, weapon, ammo, and quiver/pouch.
- Human Gun and Undead Crossbow skill; Humans use two-handed swords (no dagger), Undead use daggers.
- Etched Letter (Human) and Etched Scroll (Undead) readable class letters.
- Fealora Featherwind, Robert Rarrford, Sida Woolfred, Albert Camus, Ariel
  Gamblor, and William Zagort; Dark Ranger Clea is repurposed as a trainer.
- The Hunter's Path breadcrumb, a three-part Taming the Beast chain per race, and
  Training the Beast at Karrina Mekenda / William Zagort.
- Stormwind and Undercity guard class-trainer directions for the new Hunters.
- Six new Taming Rods with custom client/server spells, one per tame, driven by a module `AuraScript`.

## Requirements

- AzerothCore WotLK 3.3.5a (this checkout).
- Build with modules enabled: `-DMODULES=static` (AzerothCore's default).
- MySQL 8.x.
- The client-side `Patch-H.mpq` for character creation, new items, and the
  starting outfits.

## Build

Place this repository at `modules/mod-human-ud-hunters/` in the server checkout, then
build the server normally. The static module loader discovers the directory and
links it into `worldserver`.

## Install

Follow [data/sql/README.md](data/sql/README.md). Summary:

1. Apply the SQL files in `data/sql/world/base/` in filename order, after
   `mod-individual-progression` if it is installed.
2. Copy [client-patch/Patch-H.mpq](client-patch/Patch-H.mpq) into the client's
   `Data` folder.
3. Restart the worldserver and clear the client's `Cache/WDB`.

## Layout

```
src/                 C++ spell script and the Addmod_human_ud_huntersScripts loader
data/sql/            module SQL and end-user install documentation
client-patch/        DBC patch build script and Patch-H.mpq
docs/                data notes and design references
```

## Design notes

- [docs/data-notes.md](docs/data-notes.md) — live-DB research for the trainers,
  quests, models, and ID ranges.
- [data/sql/README.md](data/sql/README.md) — install, verify, and rollback.
- [client-patch/README.md](client-patch/README.md) — what Patch-H.mpq contains and
  how to rebuild it.

## License

TBD — inherited from the AzerothCore project once the repository is published.
