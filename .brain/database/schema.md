# Database Schema

## Purpose
Tracks persistent data. Sayso has **no server database**. The only persistence is local to the user's Mac.

## How To Use
- Update when the local history store or settings storage changes shape. If a server DB is ever added, document it here first.

## Current State
- No server, no cloud DB, no accounts, no Prisma. `db:migrate`/`db:push` do not apply.
- Local-only stores (planned, M2 for history):

| Store | Where | Content |
|---|---|---|
| Settings | `UserDefaults` (`app.sayso.mac`) | hotkey mode/trigger key, language, model, stop behavior, engine choice, server URL |
| HistoryStore | `~/Library/Application Support/Sayso/` (format TBD: JSON lines or SQLite/SwiftData) | finished transcripts |
| Models | `~/Library/Application Support/Sayso/models/` (planned; may become `Sayso/models/`) | ggml `.bin` files (not user data; re-downloadable) |
| Vocabulary | UserDefaults or small JSON | custom terms for Whisper's initial prompt |

## History Record (planned)
- `id` (UUID), `createdAt`, `durationSeconds`, `language`, `model`, `text`, `targetApp` (bundle ID, optional), `insertedLive` (Bool).
- Retention: last N entries (configurable), user can clear all; stored unencrypted locally (consider opt-out/disable for sensitive dictation).

## Privacy Notes
- History may contain sensitive speech: provide "disable history" and "clear history"; never export or sync it.
