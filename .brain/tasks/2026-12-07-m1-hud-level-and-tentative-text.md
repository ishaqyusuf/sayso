# M1: HUD showing mic level and tentative words

## Purpose
Floating, non-activating panel near the cursor showing mic level, timer and the greyed tentative tail.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M1 (epic: [M1: Personal MVP — "I can use it everywhere"](2026-12-07-m1-personal-mvp.md)).

## Task
- Status: In Progress
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M1

## Checklist
- [ ] Borderless always-on-top panel that never steals focus
- [ ] Mic level meter and elapsed timer from `AudioRecorder`
- [ ] Greyed `LiveUpdate.tentative` text
- [ ] Error/status messages (e.g. "copied to clipboard", model missing)
- [ ] Positioned near the caret/mouse; hides on stop/cancel

## Done When
- HUD appears on start, updates in real time, never takes keyboard focus from the target app.

## References
- `Sayso/App/`
- `../system/architecture.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
