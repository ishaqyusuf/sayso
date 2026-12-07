# Database Migrations

## Purpose
How schema/storage changes are applied. No server database exists, so there are no migrations yet.

## How To Use
- Record each change to the local history store format here with a version number.
- Add a migration step in code before changing a stored format; never break existing users' history.

## Current State
- Storage version: none (history store not implemented; planned M2).
- No Prisma and no `db:migrate`/`db:push` scripts in this repo. If a Prisma-backed service is ever added (e.g. the website), then: run `bun db:migrate` and `bun db:push` after schema changes when those root scripts exist, and do not manually create migration files; keep commands aligned with root `package.json` and `packages/db` scripts.

## Local Store Versioning (when implemented)
- Include a `schemaVersion` in the history file/DB.
- On launch: read version → migrate forward → write new version. Keep a backup of the previous file for one launch.

## Log
| Version | Date | Change |
|---|---|---|
| — | — | (none yet) |
