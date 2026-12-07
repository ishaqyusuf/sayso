# AI Workflow

## Purpose
How AI agents (and humans) work with the Sayso Brain from task start to final response.

## How To Use
- Follow this order for every task. Update when the workflow changes.

## Before Work
1. Read `BRAIN.md`, `SYSTEM_OVERVIEW.md`, `system/overview.md`, `system/architecture.md`, `engineering/ai-rules.md`, `engineering/coding-standards.md`, `tasks/in-progress.md`.
2. Open the dedicated task file the in-progress ledger points to.
3. For feature work read `features/<feature>.md` and related ADRs in `decisions/`.
4. Read `Sayso/Shared/Contracts.swift` before touching any module boundary.

## During Work
- Stay in your module (see `engineering/repo-structure.md` for ownership). Several agents may edit the same folder concurrently: do not touch files you do not own.
- Do not change `Contracts.swift` unilaterally; coordinate first, then update `api/contracts.md` and `system/architecture.md`.
- Test engine changes headlessly with `sayso-cli` before wiring UI.

## After Work (Brain Impact Check)
- Feature behavior changed → update/create `features/<feature>.md`.
- Architecture or module boundary changed → update `system/architecture.md` (+ ADR in `decisions/` if durable).
- Interface changed → update `Contracts.swift` notes in `api/contracts.md`.
- History store schema changed → update `database/*.md`.
- Task state changed → update the dedicated task file and move its pointer between ledgers.
- Bug found/fixed → `bugs/README.md` and a bug file from `templates/bug.md`.

## Final Response
List the Brain files updated, or write `No Brain documentation updates required` with a short rationale.

## Task Files
- One dedicated file per task: `tasks/YYYY-MM-DD-<slug>.md`.
- Ledgers (`backlog.md`, `in-progress.md`, `done.md`, `roadmap.md`) are pointer-only: title link + status.
- If a repository-local `.scratch/` ticket becomes the execution source of truth, the Brain task keeps only title, status, relative Scratch link, created and last-updated dates.
