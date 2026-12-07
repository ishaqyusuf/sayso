# Database Relationships

## Purpose
Entity relationships for persistent data. Currently trivial because there is no relational/server database.

## How To Use
- Fill in when the history store gains more than one entity (e.g. sessions, per-app profiles, vocabulary lists).

## Current State
- Single entity planned: `HistoryEntry` (flat, no foreign keys).
- Settings are key-value; no relationships.

## Possible Future Relationships (M2–M4)
- `AppProfile` (per-app settings, M4) → keyed by target app bundle ID; optional link from `HistoryEntry.targetApp`.
- `VocabularyList` → many terms; referenced by the active profile.
- `HistoryEntry` → none required.
