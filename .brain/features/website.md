# Feature: Website (public landing page)

## Purpose
The public landing page at https://sayso-mac.vercel.app explains Sayso, shows it working, and sends visitors to GitHub to build from source and star the repo. It is a static TanStack Start site in `website/` (see ADR 0007).

## How To Use
- Update when page content, claims, sections, hosting or the stats mechanism change. Keep claims in sync with the app: if a number or feature changes in the app, change it in `website/src/lib/site.ts` too.

## Behavior
- **Hero**: "Double-tap ⌘. Talk. Watch it type." above an HTML macOS desktop. A scripted dictation (`src/lib/dictation-demo.ts`) types an email into a Mail window at a coral caret. The HUD capsule shows level bars, dim typed words, bright tentative words (one word is revised before it's typed) and a timer. The menu-bar glyph switches idle → listening → processing. The ⌘ keys light up on start and stop. A readout shows the phase, typed words and "0 bytes uploaded". A Replay button restarts it. The demo starts when the stage scrolls into view and loops.
- **Sections**: numbers band (0.7 s / ~1.5 s / 0 bytes / 15 + auto), how it works (three menu-bar states, highlighted live from the demo), privacy network ledger, features, comparison vs typical cloud dictation (hedged), GitHub card, build-from-source terminal with copy, roadmap (signed download, Chrome extension, Windows: "Coming", no dates), FAQ (`<details>`), footer.
- **Calls to action**: primary "Build from source" (→ `#install`), secondary "Star on GitHub" with the live count. "Signed download coming soon" is shown; there is no download link.
- **Stars**: the build-time snapshot is in the HTML, then the browser refreshes it (GitHub API, cached 10 min per session; failures keep the snapshot). Shows stars, forks, license and last push.

## Contracts / Interfaces
- GitHub REST `GET /repos/ishaqyusuf/sayso`: `stargazers_count`, `forks_count`, `pushed_at`, `license.spdx_id`.
- `RepoSnapshot` in `website/src/lib/repo.ts`.

## Edge Cases
- 0 stars renders as "0", and large counts as "1.2k".
- GitHub rate limit or offline: the snapshot stays in place and nothing errors.
- `prefers-reduced-motion`: the demo shows the finished email and a still HUD; animations and transitions are off.
- Phones: the desktop scene becomes one Mail window with the HUD below it, and the comparison table becomes stacked cards. No horizontal scroll at 375 px.

## Settings / Fallbacks
- `GITHUB_TOKEN` (optional, build env) raises the build-time API limit.
- `SITE_URL` in `src/lib/site.ts` drives canonical, OG, JSON-LD, robots and the sitemap (update `public/robots.txt` and `public/sitemap.xml` with it).

## Acceptance
- The live URL serves prerendered HTML with the title, the canonical and OG tags, and the star count in the markup.
- Lighthouse (2026-12-09, live): mobile 100/100/100/100 (LCP 1.1 s, CLS 0); desktop 100/100/100/100 (LCP 0.2 s, CLS 0.001).
- Screenshots: `website/screenshots/live-desktop.png`, `live-desktop-full.png`, `live-mobile.png`, `live-mobile-full.png`.

## Related
- ADRs: `../decisions/0007-website-tanstack-start-static-on-vercel.md`, `../decisions/0006-app-and-menu-bar-icon-caret-wave.md` (brand, favicons)
- Tasks: `../tasks/2026-12-07-m3-website-landing-download.md`
- Workshop: `https://workshop.localhost/sayso/website/landing`
