# M2: "Use my own server" engine (HTTPServerEngine)

## Purpose
Alternate `TranscriptionEngine` that posts audio to a user-run whisper-server.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M2 (epic: [M2: Daily-driver polish](2026-12-07-m2-daily-driver-polish.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M2

## Checklist
- [ ] `HTTPServerEngine` implementing `TranscriptionEngine` against `http://127.0.0.1:8080/inference` (URL configurable)
- [ ] Settings toggle and connection test
- [ ] Restrict to loopback unless the user explicitly overrides
- [ ] Document in `../api/endpoints.md`

## Done When
- Live dictation works with the HTTP engine selected.

## References
- `Sayso/Engine/`
- `../decisions/0002-embed-whisper-cpp-with-optional-http-engine.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
