# System Overview

## Purpose
One-page summary of what Sayso is and how it works. Detail lives in `system/overview.md` and `system/architecture.md`.

## How To Use
- Keep this to one screen. Update when the product shape or the main pipeline changes.

## What It Is
Free, offline, private dictation for any app. A menu-bar app listens for a double-tap of ⌘, records the mic, transcribes locally with whisper.cpp, and types confirmed words into the focused app while the user is still speaking.

## Core Pipeline
```
Double-tap ⌘ (HotkeyMonitor)
  → AudioRecorder (AVAudioEngine, 16 kHz mono Float32) + HUD (level, timer, tentative text)
  → StreamingTranscriber (LocalAgreement-2) re-transcribes a sliding window every ~0.5–1 s
      via TranscriptionEngine (WhisperCppEngine | HTTPServerEngine)
  → confirmed words → TextInserter types them at the cursor (never retracted)
Double-tap ⌘ again (or Esc to cancel)
  → flush remaining audio → type the rest → HistoryStore saves the full transcript
```

## Key Facts
- Language/stack: Swift 5 mode, SwiftUI + AppKit, macOS 14+, XcodeGen, whisper.xcframework (vendored in `Vendor/`).
- Default model: `ggml-large-v3-turbo-q5_0.bin` (~550 MB); `ggml-base.bin` as fast fallback.
- Permissions: Microphone, Accessibility (key monitoring + synthetic input); possibly Input Monitoring.
- Distribution: outside the Mac App Store (Developer ID + notarization + Sparkle).
- Privacy: audio never leaves the device; no analytics by default.
- No server, database or public API (see `database/schema.md`, `api/endpoints.md`).

## Where To Go Next
- Interfaces: `Sayso/Shared/Contracts.swift`, `system/architecture.md`.
- Why choices were made: `decisions/`.
- What is being built: `tasks/in-progress.md`, `product/roadmap.md`.
