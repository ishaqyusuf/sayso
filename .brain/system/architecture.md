# Architecture

## Purpose
Module map, interfaces, threading and data flow for the macOS app. Interfaces are defined in `Sayso/Shared/Contracts.swift`; this file explains how the pieces fit.

## How To Use
- Update when a module is added/removed, a boundary moves, or Contracts change. Add an ADR for durable decisions.

## Module Diagram
```
┌────────────────────────── Sayso.app (menu bar) ──────────────────────────┐
│  App/  SessionController · SettingsView · OnboardingView · HistoryWindow  │
│          │ owns                                                           │
│  ┌───────┴─────────┬───────────────────┬────────────────┬──────────────┐ │
│  │ System/         │ Audio/            │ Engine/        │ App/UI       │ │
│  │ HotkeyMonitor   │ AudioRecorder     │ StreamingTranscriber           │ │
│  │ (HotkeyMonitoring)  (16k mono)      │ (LiveTranscriber, LocalAgreement)│
│  │ TextInserter    │   │ chunks        │   │ uses                       │ │
│  │ (TextOutput)    │   ▼               │   ▼                            │ │
│  │                 │ ─ append() ─────▶ │ TranscriptionEngine            │ │
│  │                 │                   │  ├ WhisperCppEngine (Metal)    │ │
│  │                 │                   │  └ HTTPServerEngine (optional) │ │
│  │                 │                   │ ModelManager · PostProcessor   │ │
│  └─────────────────┴───────────────────┴────────────────┴──────────────┘ │
│  HUDWindow  ◀── LiveUpdate.tentative      HistoryStore ◀── final text     │
└───────────────────────────────────────────────────────────────────────────┘
        ▲ later: Native Messaging host  ◀──▶  Chrome extension (M5b)
```

## Data Flow (live session)
```
HotkeyMonitor.onTrigger
  → SessionController.start()
      AudioRecorder.start()  ──chunks (audio thread)──▶ LiveTranscriber.append(samples)
      LiveTranscriber.start(language, vocabularyPrompt)
  loop every ~0.5–1 s inside StreamingTranscriber:
      engine.transcribe(window, language, prompt: confirmedText) → [TranscriptSegment]
      compare with previous pass (LocalAgreement-2) → newlyConfirmed + tentative
      onUpdate(LiveUpdate) on main thread
        → TextOutput.type(newlyConfirmed)   // append-only
        → HUD.show(tentative)
HotkeyMonitor.onTrigger again → LiveTranscriber.finish() → final onUpdate → HistoryStore.save(full)
HotkeyMonitor.onCancel (Esc) → LiveTranscriber.cancel(), discard
```

## Interfaces (from Contracts.swift)
| Protocol | Role | Owner |
|---|---|---|
| `TranscriptionEngine` | `load()`, `transcribe(samples, language, prompt) → [TranscriptSegment]`; `AnyObject, Sendable` | `Sayso/Engine` |
| `LiveTranscriber` | `start`, `append` (thread-safe, audio thread), `finish() async → String`, `cancel`; `onUpdate: (LiveUpdate)` on main | `Sayso/Engine` |
| `HotkeyMonitoring` | `onTrigger`, `onCancel`, `isSessionActive`, `triggerKey: TriggerKey (either/left/right)`, `start() → Bool` | `Sayso/System` |
| `TextOutput` | `canTypeIntoFocusedApp`, `type`, `paste → Bool`, `copyToClipboard` | `Sayso/System` |
Shared types: `AudioSamples = [Float]` (16 kHz mono Float32 in [-1,1]), `kWhisperSampleRate = 16000`, `TranscriptSegment`, `LiveUpdate`.

## Module Responsibilities
- **HotkeyMonitor** — `NSEvent` global monitor on `.flagsChanged` or `CGEventTap`; double-tap of ⌘ alone within ~300 ms; Esc while session active; configurable left/right/either.
- **AudioRecorder** — AVAudioEngine input tap, resample to 16 kHz mono, level metering for the HUD.
- **WhisperCppEngine** — embeds `whisper.xcframework` (Metal, Core ML optional); loads the model once and keeps it warm.
- **HTTPServerEngine** — POSTs WAV to a user-run `whisper-server` (e.g. `http://127.0.0.1:8080/inference`); dev aid and "use my own server" option.
- **StreamingTranscriber** — owns the sliding window, runs passes serially, applies LocalAgreement-2, trims confirmed audio at segment boundaries, passes confirmed text as the prompt. See `features/live-typing.md`.
- **TextInserter** — live keystrokes via CGEvent; paste via clipboard + ⌘V with clipboard restore; secure-field detection. See `features/text-insertion.md`.
- **HUD** — borderless floating panel near the caret/mouse: level meter, timer, greyed tentative text, errors.
- **HistoryStore** — local persistence of finished transcripts (copy / re-insert). See `database/schema.md`.
- **ModelManager** — model folder, download with progress and SHA-256, resumable, switching, idle unload.
- **PostProcessor** (M2/M4) — trim, vocabulary, optional Ollama clean-up.

## Threading Rules
- Audio thread: only copy samples into a thread-safe queue (`append`). No locks that can block, no allocation, no `await`.
- Transcription passes run serially on a background queue/actor; never overlap two passes on the same context.
- All `onTrigger`, `onCancel` and `onUpdate` callbacks are delivered on the main thread.

## Headless Harness
`sayso-cli` (target in `project.yml`, sources `Tools/sayso-cli`, `Sayso/Engine`, `Sayso/Shared`) transcribes a WAV in batch or simulated-live mode so engine logic is testable without UI or permissions.

## Risks
- Accidental triggers (tune window, right-⌘ only, easy Esc).
- Clipboard clobbering (always restore; history as safety net).
- Secure input fields/Secure Keyboard Entry block synthetic input → fall back to clipboard + HUD message.
- Model download size 150 MB–1.5 GB → small options, resumable downloads.
- Memory: load once, keep warm, optional idle unload.
- Language auto-detect on short clips can be wrong → test `auto` vs fixed.
- Siri "press Command twice" conflict → disable in System Settings or default to right ⌘.
