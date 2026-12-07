# M1: Hard-coded model path and language (auto or fixed)

## Purpose
Minimal configuration for M1: a fixed model file location and a language constant (auto-detect or a fixed ISO code).

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M1 (epic: [M1: Personal MVP — "I can use it everywhere"](2026-12-07-m1-personal-mvp.md)).

## Task
- Status: In Progress
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M1

## Checklist
- [ ] Single constant/config for the ggml model path (planned `~/Library/Application Support/Sayso/models/ggml-large-v3-turbo-q5_0.bin`; decide whether to rename the folder to Sayso)
- [ ] Language constant: `nil` (auto) or ISO code; compare auto vs fixed on short clips
- [ ] Clear HUD/menu error when the model file is missing
- [ ] Prefer `ggml-base.bin` fallback path for quick tests

## Done When
- App loads the model from the fixed path and transcribes in the chosen language; missing model produces a clear message.

## References
- `Sayso/Engine/`
- `Sayso/App/`
- `../product/roadmap.md` (M0 benchmark)

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
