# M4: Optional local AI clean-up via Ollama

## Purpose
Offline LLM clean-up (remove um/uh, punctuation, lists), off by default.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M4 (epic: [M4: Advanced mode extras (optional)](2026-12-07-m4-advanced-mode.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M4

## Checklist
- [ ] PostProcessor using `http://127.0.0.1:11434`
- [ ] Model selection and prompt
- [ ] Decide how it applies to live typing (likely finish-time only)
- [ ] Clear privacy note

## Done When
- Enabled clean-up improves output and never sends data off-device.

## References
- `../api/endpoints.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
