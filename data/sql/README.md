# Module SQL

No SQL has shipped yet. This file is the end-user install guide; it is updated with
every SQL change.

## Layout

```
data/sql/world/base/        current world content, applied on a fresh install
data/sql/world/updates/     one-way world updates, applied once
data/sql/characters/base/   current character content
data/sql/characters/updates/
data/sql/auth/base/         current auth content
data/sql/auth/updates/
```

Files are applied in filename order. `base/` files must be safe to re-run.

## Install

TBD — populated with the first content SQL.

## Verify

TBD — one query per feature, with the expected result.

## Rollback

TBD — inverse SQL or "restore the table snapshot".
