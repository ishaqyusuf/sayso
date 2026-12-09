# Sayso Brain

## Purpose
Entry point to the Sayso Project Brain: the repository-local memory and source of truth for architecture, product state, decisions and Brain-owned tasks. Read this first, then follow the links.

## How To Use
- Read `SYSTEM_OVERVIEW.md` for the one-page picture, then `PROJECT_INDEX.md` to find anything else.
- Update the matching Brain file whenever a meaningful change lands (see `AI_WORKFLOW.md`).
- Owner: whoever (human or agent) changes the code updates the docs in the same change.

## Project In One Paragraph
Sayso is a free, local-first voice dictation app. Double-tap ⌘ anywhere on the Mac, speak, and watch the words type themselves live at the cursor. Transcription runs on-device with whisper.cpp: no account, no internet, no audio leaves the machine. Native Swift/SwiftUI menu-bar app first; later a free public release with a download website, a Chrome extension (via Native Messaging to the local app) and a Windows version.

## Current State
- Phase: M1 "Personal MVP" in progress (see `tasks/in-progress.md`).
- Platform: macOS 14+, Apple Silicon target (developed on M1 Max, macOS 26.6, Xcode 27.2).
- Build: XcodeGen (`project.yml`) → targets `Sayso` (app) and `sayso-cli` (headless engine harness).
- Local git repo on `main` (no remote yet). `docs/PLAN.md` is the original build plan (kept in place; Brain supersedes it as living docs).

## Map
| Area | Files |
|---|---|
| Product | `product/vision.md`, `product/roadmap.md` |
| System | `system/overview.md`, `system/architecture.md`, `system/tech-stack.md`, `system/reference-projects.md` |
| Engineering | `engineering/coding-standards.md`, `engineering/repo-structure.md`, `engineering/ai-rules.md` |
| Features | `features/*.md` |
| Decisions (ADRs) | `decisions/0001…0006-*.md` |
| Data / API | `database/*.md`, `api/*.md` (no server yet; local-only notes) |
| Tasks | `tasks/` ledgers + dedicated `YYYY-MM-DD-<slug>.md` files |
| Bugs | `bugs/README.md` |
| Templates | `templates/feature.md`, `templates/adr.md`, `templates/bug.md` |

## Source Documents
- `docs/PLAN.md` — original plan (milestones, risks, open decisions).
- `Sayso/Shared/Contracts.swift` — shared Swift protocols between modules; the code-level source of truth for interfaces. Change only in coordination.
