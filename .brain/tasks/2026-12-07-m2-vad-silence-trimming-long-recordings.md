# M2: VAD silence trimming and long-recording chunking

## Purpose
Use whisper.cpp's built-in Silero VAD to skip silence and avoid hallucinations; keep long dictation stable.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M2 (epic: [M2: Daily-driver polish](2026-12-07-m2-daily-driver-polish.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M2

## Checklist
- [ ] Enable VAD in the engine path
- [ ] Drop empty/repeated passes
- [ ] Soak test 10+ minute dictation: constant latency and memory
- [ ] Window/trim tuning documented in `../features/live-typing.md`

## Done When
- No phantom text during silence; 10-minute session stays responsive.

## References
- `Sayso/Engine/`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
