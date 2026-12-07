# M3: Developer ID signing, notarization and DMG

## Purpose
Apple Developer Program enrolment; signed, notarized, stapled DMG.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M3 (epic: [M3: Free public Mac release](2026-12-07-m3-public-mac-release.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M3

## Checklist
- [ ] Enrol in the Apple Developer Program
- [ ] Enable hardened runtime + audio-input entitlement
- [ ] Scripted build → sign → notarize → staple → DMG in `scripts/`
- [ ] Verify on a clean Mac (Gatekeeper)

## Done When
- A downloaded DMG installs and runs on a clean Mac with no warnings.

## References
- `project.yml`
- `../decisions/0004-distribute-outside-mac-app-store.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
