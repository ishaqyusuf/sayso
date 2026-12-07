# API Contracts

## Purpose
Documents the contracts between components: the in-process Swift protocols (current) and the future Native Messaging protocol (planned). Source of truth for Swift is `Sayso/Shared/Contracts.swift`.

## How To Use
- Update whenever `Contracts.swift` changes or the Native Messaging contract is designed. Coordinate changes: every module codes against these.

## In-Process Contracts (`Sayso/Shared/Contracts.swift`)
- `AudioSamples = [Float]` — 16 kHz mono Float32 in [-1, 1]; `kWhisperSampleRate = 16_000`.
- `TranscriptSegment { text, start, end }` — Sendable; times in seconds relative to the buffer passed in.
- `TranscriptionEngine` (AnyObject, Sendable) — `isLoaded`; `load() async throws` (idempotent); `transcribe(_:language:prompt:) async throws -> [TranscriptSegment]` where `prompt` is previous confirmed text and `language` is an ISO code or nil for auto.
- `LiveUpdate { newlyConfirmed, tentative }` — `newlyConfirmed` is final, carries its own leading space, typed as-is after prior text; `tentative` is HUD-only.
- `LiveTranscriber` — `onUpdate` (main thread); `start(language:vocabularyPrompt:)`; `append(_:)` thread-safe from the audio thread; `finish() async -> String` (final `onUpdate` with the rest, `tentative = ""`, returns full transcript); `cancel()`.
- `TriggerKey { either, left, right }`.
- `HotkeyMonitoring` — `onTrigger`, `onCancel` (main thread), `isSessionActive`, `triggerKey`, `start() -> Bool` (false when permission missing), `stop()`.
- `TextOutput` — `canTypeIntoFocusedApp`, `type(_:)` (keystrokes, no clipboard), `paste(_:) -> Bool` (clipboard + ⌘V, restore), `copyToClipboard(_:)`.

## Planned: Native Messaging (M5b, draft, not implemented)
Chrome extension ↔ native host (shipped with the Sayso app) over stdio, length-prefixed JSON.
- Requests: `hello {version}`, `start {language?, vocabulary?}`, `audio {pcm16 base64}` (if the extension captures audio) or host-side capture, `stop`, `cancel`.
- Events: `status {ready|listening|error}`, `update {newlyConfirmed, tentative}`, `final {text}`, `error {code, message}`.
- The extension only inserts `newlyConfirmed` into the focused field and renders `tentative` as greyed text.
- Open design question: who captures audio (extension via `getUserMedia` vs the app). See ADR 0005.

## Change Log
| Date | Change |
|---|---|
| 2026-12-07 | Initial contracts documented from `Contracts.swift`. |
