# mod-human-ud-hunters

An AzerothCore WotLK 3.3.5a module. The gameplay behavior is defined by `spec.md`
in the server checkout; this repository currently contains a buildable skeleton so
the loader, build, and database-test pipeline can be verified before feature work.

## Status

Skeleton — no gameplay changes yet.

## Requirements

- AzerothCore WotLK 3.3.5a (this checkout).
- Build with modules enabled: `-DMODULES=static` (AzerothCore's default).
- MySQL 8.x for SQL updates.

## Build

Place this repository at `modules/mod-human-ud-hunters/` in the server checkout, then
build the server normally. The static module loader discovers the directory and
links it into `worldserver`.

## Install

No SQL is applied by this skeleton. When content lands, `data/sql/README.md` will
list the target databases, file order, verification queries, and rollback steps.

## Layout

```
src/                 C++ scripts and the Addmod_human_ud_huntersScripts loader
data/sql/            module SQL and end-user install documentation
docs/                data notes and design references
```

## Design notes

Read-only DB research and open questions: [docs/data-notes.md](docs/data-notes.md).

## License

TBD — inherited from the AzerothCore project once the repository is published.
