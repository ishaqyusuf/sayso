# Project Index

## Purpose
Flat index of every Brain document and key source file, so an agent can jump straight to what it needs.

## How To Use
- Add a line when you create a Brain file or a new top-level source module.
- Keep one line per entry.

## Brain Root
- `BRAIN.md` — entry point and current state
- `SYSTEM_OVERVIEW.md` — one-page system summary
- `AI_WORKFLOW.md` — how agents work with the Brain
- `AI_PROMPT_RULES.md` — non-negotiable rules for agents + global coding rules pointer

## Product
- `product/vision.md` — vision, principles, audience, non-goals
- `product/roadmap.md` — milestones M0–M5 with scope and exit criteria

## System
- `system/overview.md` — components and runtime behavior
- `system/architecture.md` — module diagram, interfaces, threading, data flow
- `system/tech-stack.md` — technologies and versions
- `system/reference-projects.md` — external products/repos used as references + local standards repos

## Engineering
- `engineering/coding-standards.md` — Swift conventions + global rules pointer
- `engineering/repo-structure.md` — folder layout and ownership
- `engineering/ai-rules.md` — extra rules for AI contributors in this repo

## Features
- `features/live-typing.md` — LocalAgreement live typing
- `features/double-tap-trigger.md` — ⌘ double-tap gesture and conflicts
- `features/text-insertion.md` — typing vs paste, secure fields, fallbacks
- `features/website.md` — public landing page (sayso-mac.vercel.app)

## Decisions (ADRs)
- `decisions/0001-native-swift-over-electron-tauri.md`
- `decisions/0002-embed-whisper-cpp-with-optional-http-engine.md`
- `decisions/0003-live-typing-via-localagreement-2.md`
- `decisions/0004-distribute-outside-mac-app-store.md`
- `decisions/0005-chrome-extension-via-native-messaging.md`
- `decisions/0006-app-and-menu-bar-icon-caret-wave.md`
- `decisions/0007-website-tanstack-start-static-on-vercel.md`

## Data / API
- `database/schema.md`, `database/relationships.md`, `database/migrations.md` — local history store only; no server DB
- `api/endpoints.md`, `api/contracts.md`, `api/permissions.md` — no public API; future Native Messaging contract

## Tasks
- `tasks/in-progress.md`, `tasks/backlog.md`, `tasks/done.md`, `tasks/roadmap.md` — pointer-only ledgers
- `tasks/YYYY-MM-DD-<slug>.md` — one dedicated file per task (milestone epics + items)

## Bugs and Templates
- `bugs/README.md`, `templates/feature.md`, `templates/adr.md`, `templates/bug.md`

## Key Source Files
- `Sayso/Shared/Contracts.swift` — shared protocols (TranscriptionEngine, LiveTranscriber, HotkeyMonitoring, TextOutput)
- `project.yml` — XcodeGen project definition
- `docs/PLAN.md` — original build plan
