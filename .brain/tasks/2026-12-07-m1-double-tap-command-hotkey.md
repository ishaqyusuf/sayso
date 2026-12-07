# M1: Double-tap ⌘ start/stop, Esc cancel

## Purpose
Global trigger: double-tap of ⌘ alone starts, double-tap again stops and inserts, Esc cancels during a session.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M1 (epic: [M1: Personal MVP — "I can use it everywhere"](2026-12-07-m1-personal-mvp.md)).

## Task
- Status: In Progress
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M1

## Checklist
- [ ] `HotkeyMonitor` implements `HotkeyMonitoring` (NSEvent global monitor or CGEventTap)
- [ ] Double-tap detection: ⌘ alone, both taps within ~300 ms, any other key resets
- [ ] `TriggerKey` either/left/right honoured
- [ ] Esc → `onCancel` only while `isSessionActive`
- [ ] `start()` returns false when Accessibility/Input Monitoring is missing
- [ ] Unit tests for the tap-timing state machine

## Done When
- ⌘C/⌘V never trigger; double-tap reliably toggles dictation; Esc cancels. Siri conflict documented.

## References
- `Sayso/System/`
- `../features/double-tap-trigger.md`
- `Sayso/Shared/Contracts.swift`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
