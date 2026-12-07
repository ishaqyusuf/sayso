# M2: Custom vocabulary passed as Whisper's initial prompt

## Purpose
User-defined names and terms improve recognition via the initial prompt.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M2 (epic: [M2: Daily-driver polish](2026-12-07-m2-daily-driver-polish.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M2

## Checklist
- [ ] Vocabulary editor in Settings
- [ ] Pass vocabulary as `vocabularyPrompt` to `LiveTranscriber.start`
- [ ] Combine with confirmed-text prompt without exceeding Whisper's prompt limit
- [ ] Evaluate impact on accuracy with sample audio

## Done When
- Listed terms are recognised more reliably in a before/after test.

## References
- `Sayso/Shared/Contracts.swift`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
