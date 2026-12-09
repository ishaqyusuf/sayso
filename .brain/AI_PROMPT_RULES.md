# AI Prompt Rules

## Purpose
Hard rules every agent must follow when working in this repository. Short and non-negotiable.

## How To Use
- Read before starting work. Update only when a rule is added or retired by the owner.

## Project Rules
- Privacy first: audio and transcripts never leave the device. No network calls with user content, no analytics by default. Model downloads are the only expected network use.
- Never commit/log transcripts, audio or user vocabulary in plain debug output that ships.
- Live typing is append-only: only LocalAgreement-confirmed text is typed; never type tentative text and never rely on deleting typed text.
- Keep `Sayso/Shared/Contracts.swift` stable; interface changes need coordination and Brain updates.
- Respect module ownership (`Sayso/Engine`, `Sayso/System`, `Sayso/Audio`, `Sayso/App`). Do not edit another module's files without agreement.
- Audio-thread code must not allocate, lock or call into Swift concurrency; hand samples off to a queue.
- Keep stable code signing for local builds (ad-hoc signing loses the Accessibility grant on every rebuild).
- Local git repo on `main`; commit your own completed work, never push or create worktrees unless the owner asks.

## Non-Negotiable Architecture Rules
These come from the owner's standard architecture and apply to any **Next.js/React web code** in this project (the future download website, M3). They do not apply to the native Swift app.
- Midday is the primary standard for pages, tables, modals, sheets, sidebar, forms, onboarding, layouts, tRPC calls, loading states, error states, and caching patterns.
- Use shadcn standard components and patterns for UI. Never directly modify shadcn source components; create wrapper components for project-specific behavior.
- Use GND as the reference for the standard notification package system.
- Use Plot Keys as the reference for local URL handling, portless/proxy support, and generated links.
- Add `app/[...slug]/page.tsx` as a catch-all route that redirects to `/` unless the repository has an explicit reason to diverge.
- For Prisma database updates, when the repository root has `db:migrate` and `db:push` scripts, run `bun db:migrate` and `bun db:push` after schema changes; do not manually create migration files. (Sayso has no Prisma/server DB today.)

<!-- BEGIN GLOBAL PERSONAL CODING RULES (managed by project-brain-initializer) -->
## Global Personal Coding Rules

Canonical rules live in:

- `/Users/M1PRO/.me/coding-standards/global.md`

Add `/Users/M1PRO/.me/coding-standards/nextjs.md` when working on the Next.js website. Expo rules (`expo.md`) do not apply to this repository.
<!-- END GLOBAL PERSONAL CODING RULES -->
