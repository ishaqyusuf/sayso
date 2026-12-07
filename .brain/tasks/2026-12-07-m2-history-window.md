# M2: History window (last N transcripts, copy / re-insert)

## Purpose
Local history of finished transcripts with copy and re-insert actions.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M2 (epic: [M2: Daily-driver polish](2026-12-07-m2-daily-driver-polish.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M2

## Checklist
- [ ] `HistoryStore` persistence (decide JSON lines vs SQLite/SwiftData) and update `../database/schema.md`
- [ ] History window listing last N entries with search
- [ ] Copy and re-insert actions
- [ ] Clear history and disable history options

## Done When
- Every finished dictation appears in history; re-insert pastes it at the cursor.

## References
- `../database/schema.md`
- `../database/migrations.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
