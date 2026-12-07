# Coding Standards

## Purpose
Implementation rules for Sayso's Swift code (and notes for future web code). Short; the global personal rules are linked below, not copied.

## How To Use
- Update when a convention is agreed. Prefer linking to canonical sources over duplicating text.

## Swift / macOS
- Swift 5 language mode, deployment target macOS 14.0. Prefer value types; `final class` for reference types; mark protocol conformers `Sendable` where the contract says so.
- Code against `Sayso/Shared/Contracts.swift` protocols, not concrete types, across module boundaries. Inject dependencies (engine, text output, hotkey monitor) into the session controller so they can be faked.
- Concurrency: transcription passes on a dedicated actor/serial queue; UI and callbacks on the main thread; the audio thread only enqueues samples (no allocation, locks or `await`).
- No force-unwraps or `try!` outside tests; surface failures to the HUD/log with an actionable message.
- Keep files focused: one type per file, file name = type name. Group by module folder (`App`, `Audio`, `Engine`, `System`, `Shared`).
- Logging: `os.Logger` with subsystem `app.sayso.mac`. Never log transcript text, audio or vocabulary at `info` or above.
- Settings via `UserDefaults`/`@AppStorage` with typed keys in one place; no scattered string keys.
- No network calls other than the documented ones (model download, Sparkle, optional user-configured whisper server).
- Tests: engine logic (LocalAgreement, window trimming, hotkey timing state machine) must be unit-testable without UI, mic or permissions; use `sayso-cli` for end-to-end engine checks on WAV files.
- Comments explain why, not what; public protocols carry doc comments (as in `Contracts.swift`).

## Web (future website, `website/`)
- TypeScript strict. Follow the Non-Negotiable Architecture Rules in `AI_PROMPT_RULES.md` (Midday, shadcn wrappers, catch-all route). Not applicable to the Swift app.

<!-- BEGIN GLOBAL PERSONAL CODING RULES (managed by project-brain-initializer) -->
## Global Personal Coding Rules

Canonical rules live in:

- `/Users/M1PRO/.me/coding-standards/global.md`

Add `/Users/M1PRO/.me/coding-standards/nextjs.md` when working on the Next.js website. Expo rules (`expo.md`) do not apply to this repository.
<!-- END GLOBAL PERSONAL CODING RULES -->
