# M2: Settings (hotkey mode, stop behavior, language, model picker)

## Purpose
SwiftUI settings window to configure how dictation is triggered and which model/language is used.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M2 (epic: [M2: Daily-driver polish](2026-12-07-m2-daily-driver-polish.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M2

## Checklist
- [ ] Hotkey mode: double-tap / hold-to-talk (right ⌥ or Fn) / custom
- [ ] Trigger key: either/left/right ⌘
- [ ] Stop behavior: double-tap again or single tap
- [ ] Language picker (auto or fixed) and model picker
- [ ] Insertion mode: live typing vs insert when finished
- [ ] Persist via typed UserDefaults keys

## Done When
- Changing a setting takes effect without restart and persists across launches.

## References
- `../features/double-tap-trigger.md`
- `../database/schema.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
