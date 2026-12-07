# M3: Sparkle auto-updates

## Purpose
In-app update checks via Sparkle with a hosted appcast.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M3 (epic: [M3: Free public Mac release](2026-12-07-m3-public-mac-release.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M3

## Checklist
- [ ] Add Sparkle dependency; note in `../system/tech-stack.md`
- [ ] Generate EdDSA keys; store private key safely
- [ ] Host appcast; sign update archives
- [ ] Test an update from version N to N+1

## Done When
- An older build updates itself to a newer release.

## References
- `../decisions/0004-distribute-outside-mac-app-store.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
