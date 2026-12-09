# ADR 0007: Website: TanStack Start (static prerender) on Vercel

- Status: Accepted
- Date: 2026-12-09

## Purpose
Record how the public Sayso website is built and hosted.

## Context
- Sayso went public on GitHub (`ishaqyusuf/sayso`) on 2026-12-09 and needs a landing page with a live star count, SEO and a good Lighthouse score.
- The owner asked for TanStack, bun, TypeScript and Tailwind, deployed to a public Vercel URL. Earlier Brain notes assumed Next.js (`AI_PROMPT_RULES.md`, `system/tech-stack.md`); this ADR supersedes that assumption for the website.
- The page is marketing only: no auth, no forms, no backend. Privacy rule: the site must not collect anything about visitors.
- The owner's existing TanStack app (`_turbo/gnd/apps/web`) uses TanStack Start with a Vite plugin, `src/routes`, `src/router.tsx` and an `@/` alias, as a standalone app.

## Decision
- `website/` is a standalone **TanStack Start** app (React 19, Vite 8, Tailwind v4, bun, TypeScript). It is **prerendered to static HTML** (`tanstackStart({ prerender: { enabled: true } })`). Output is `dist/client`, with no server functions and no runtime backend.
- **GitHub stats**: `scripts/repo-snapshot.ts` fetches `api.github.com/repos/ishaqyusuf/sayso` inside `vite.config.ts` at build time and injects it as `__REPO_SNAPSHOT__`, so the prerendered HTML has real numbers. In the browser, `useRepoStats` refreshes from the same API, caches for 10 minutes in `sessionStorage`, and keeps the build snapshot on any failure. A failed build-time fetch falls back to the last known values; it never fails the deploy.
- **Hosting**: Vercel project `sayso` (team `ishaqyusufs-projects`) with Root Directory `website`, connected to the GitHub repo, so every push to `main` deploys to production. `website/vercel.json` sets the bun install/build commands, `dist/client` as the output, and immutable caching for `/assets/*`.
- **Domain**: `https://sayso-mac.vercel.app`. `sayso.vercel.app` belongs to another account. Vercel also auto-assigned `sayso-pied.vercel.app`. The GitHub repo homepage points to `sayso-mac`.
- **Tailwind sources** are pinned with `@import "tailwindcss" source("..")` (that is, `src/`). Without it, a build with no `.git` (a CLI upload) also scans `dist/`. The SSR and client builds then emit different CSS hashes, and the prerendered HTML links a stylesheet that doesn't exist.
- The design comes from Workshop `sayso/website/landing`, direction **02 Desktop Stage**.

## Alternatives Considered
- **TanStack Router + Vite SPA**: simpler build, but it ships an empty HTML shell, which is worse for SEO, social previews and LCP. Prerendering with Start gives static HTML with the same router.
- **Next.js** (the earlier assumption): the owner asked for TanStack for this site.
- **Live star count through a serverless function**: it would add a backend and cold starts. A build-time snapshot plus a browser refresh is enough for a star badge.

## Consequences
- Positive: Lighthouse 100/100/100/100 on mobile and desktop; static output works on any CDN; nothing collected about visitors (no analytics).
- Negative / costs: the browser refresh uses GitHub's unauthenticated limit (60/hour per visitor IP; cached per tab session). The build-time number goes stale between deploys.
- Because Root Directory is `website`, `vercel deploy` must run from the repo root (or just push to `main`). Running it from `website/` fails with "website/website does not exist".
- Follow-ups: add a real download section and a changelog when the signed DMG ships (M3); consider a custom domain.

## References
- Workshop: `https://workshop.localhost/sayso/website/landing` (pick: revision `813b6175-d0e1-4d21-8124-e44563d9ec69`).
- Feature: `../features/website.md`. Task: `../tasks/2026-12-07-m3-website-landing-download.md`.
- Code: `website/` (`vite.config.ts`, `scripts/repo-snapshot.ts`, `src/hooks/use-repo-stats.ts`, `src/lib/dictation-demo.ts`).
