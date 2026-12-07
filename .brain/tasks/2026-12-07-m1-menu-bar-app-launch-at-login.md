# M1: Menu-bar app (no Dock icon), launch at login

## Purpose
Agent-style app that lives in the menu bar, with a status item menu (start/stop, quit) and launch at login.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M1 (epic: [M1: Personal MVP — "I can use it everywhere"](2026-12-07-m1-personal-mvp.md)).

## Task
- Status: In Progress
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M1

## Checklist
- [ ] App target builds from `project.yml` with `LSUIElement: true`
- [ ] Status item with menu: toggle dictation, status, Quit
- [ ] Launch at login via `SMAppService.mainApp`
- [ ] SessionController owns the dictation lifecycle and wires modules through `Contracts.swift` protocols
- [ ] Permission checks surfaced (mic, Accessibility) with a clear menu message

## Done When
- App appears only in the menu bar, survives reboot via login item, and can start/stop a session from the menu.

## References
- `Sayso/App/`
- `project.yml`
- `../system/overview.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
