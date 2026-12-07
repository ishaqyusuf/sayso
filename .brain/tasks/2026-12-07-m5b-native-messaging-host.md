# M5b: Native Messaging host and protocol

## Purpose
Local bridge between the extension and the Sayso app; transcription stays local.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M5b (epic: [M5b: Chrome extension (with the public release)](2026-12-07-m5b-chrome-extension.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M5b

## Checklist
- [ ] Design the message protocol in `../api/contracts.md` (who captures audio)
- [ ] Native host binary and manifest installer (`allowed_origins` = Sayso extension ID)
- [ ] Streaming updates app → extension
- [ ] Fallback: sends the user to the download page when the app is missing

## Done When
- Extension receives live updates from the app over Native Messaging.

## References
- `../api/contracts.md`
- `../api/permissions.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
