# M3: Host models (CDN/R2/GitHub Releases or Hugging Face)

## Purpose
Decide and set up where ggml models are downloaded from, with checksums.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M3 (epic: [M3: Free public Mac release](2026-12-07-m3-public-mac-release.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M3

## Checklist
- [ ] Choose host (Hugging Face direct vs own CDN/R2/GitHub Releases)
- [ ] Publish manifest with URLs, sizes, SHA-256
- [ ] Document in `../api/endpoints.md`

## Done When
- ModelManager downloads and verifies every offered model from the chosen host.

## References
- `../api/endpoints.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
