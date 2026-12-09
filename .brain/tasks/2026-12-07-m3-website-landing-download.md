# M3: Website (landing, download, setup guide, FAQ, changelog)

## Purpose
Public site for the free release.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M3 (epic: [M3: Free public Mac release](2026-12-07-m3-public-mac-release.md)).

## Task
- Status: In Progress (landing page live; signed download, setup guide and changelog wait on the DMG)
- Created: 2026-12-07
- Last updated: 2026-12-09
- Source: `docs/PLAN.md` §4 M3

## Checklist
- [x] Scaffold `website/` (TanStack Start static prerender at the owner's request; ADR 0007 supersedes the Next.js assumption)
- [x] Landing page with live-typing demo, privacy, features, how it works, comparison, live GitHub stars, build-from-source install, roadmap, FAQ
- [x] Deploy to Vercel (`sayso-mac.vercel.app`, git auto-deploy from `main`) and set the GitHub repo homepage
- [ ] Download button (blocked on [Developer ID signing, notarization and DMG](2026-12-07-m3-developer-id-notarization-dmg.md); page says "Signed download coming soon")
- [ ] Setup guide (permissions walkthrough, model sizes) and changelog
- [x] Copy review for claims (privacy, free): only supportable claims; no user counts, testimonials or invented download links

## Done When
- Visitor can understand, download and set up Sayso from the site alone.

## References
- `../engineering/repo-structure.md`
- `../decisions/0007-website-tanstack-start-static-on-vercel.md`, `../features/website.md`
- Workshop: `https://workshop.localhost/sayso/website/landing` (pick: 02 Desktop Stage)

## Progress
- 2026-12-09: Workshop with four directions (Dictated Page, Desktop Stage, Offline by Design, Double-Tap); picked 02 Desktop Stage (recommended, pre-approved by the owner). Built it in `website/` (commit `67f59ed`), deployed to Vercel project `sayso`, domain `https://sayso-mac.vercel.app` (`sayso.vercel.app` was taken). GitHub repo homepage set.

## Blockers
- None known.

## Evidence
- Lighthouse on the live URL (2026-12-09): mobile 100/100/100/100 (LCP 1.1 s, CLS 0); desktop 100/100/100/100 (LCP 0.2 s, CLS 0.001).
- `bun run typecheck` and `bun run build` (prerender) pass; prerendered HTML contains the real star count from the GitHub API.
- Browser checks at 1440 and 375 px: no horizontal overflow, demo plays and replays, reduced motion shows the final state.
- Screenshots: `website/screenshots/live-desktop.png`, `live-desktop-full.png`, `live-mobile.png`, `live-mobile-full.png`.
