# System Overview

## Purpose
Describes the Sayso runtime: what runs, what talks to what, and what the user experiences end to end.

## How To Use
- Update when a component, permission or runtime behavior changes. Module-level detail goes in `architecture.md`.

## Components
- **Menu-bar app** (`LSUIElement`, no Dock icon): owns lifecycle, settings, onboarding, history window and the dictation session controller.
- **HotkeyMonitor**: detects double-tap ⌘ (and Esc during a session) system-wide.
- **AudioRecorder**: AVAudioEngine tap, converts to 16 kHz mono Float32, streams chunks.
- **TranscriptionEngine**: batch transcription of a buffer; `WhisperCppEngine` (embedded, Metal) or `HTTPServerEngine` (user's own `whisper-server`).
- **StreamingTranscriber** (`LiveTranscriber`): sliding-window re-transcription with LocalAgreement-2 to emit confirmed words plus a tentative tail.
- **TextInserter** (`TextOutput`): types confirmed text live, pastes as fallback, copies when blocked.
- **HUD**: floating window near the cursor with mic level, timer and greyed tentative text.
- **HistoryStore**: persists finished transcripts locally.
- **ModelManager**: locates, downloads, verifies and switches ggml models.
- **PostProcessor** (later): trim, capitalization, vocabulary prompt, optional local LLM clean-up.

## Session Lifecycle
1. Idle: app resident, model loaded and warm.
2. Trigger (double-tap ⌘): start recorder, HUD, `LiveTranscriber.start`.
3. Listening: audio chunks → `append`; `onUpdate` delivers `newlyConfirmed` (typed) and `tentative` (HUD).
4. Stop (double-tap ⌘ again) → `finish()` flushes remaining text; or Esc → `cancel()` discards.
5. History saves the full transcript; HUD hides.

## Permissions
- Microphone (`NSMicrophoneUsageDescription`).
- Accessibility (global key monitoring and synthetic keystrokes/paste); Input Monitoring possibly.
- Onboarding walks through both.

## Environment
- Developed on Apple M1 Max, 64 GB, macOS 26.6, Xcode 27.2; deployment target macOS 14.0.
- Local models folder (planned): `~/Library/Application Support/Sayso/models/` per PLAN; may be renamed to Sayso in M1/M3 (track in the model-path task).
- Local tools available: `whisper-cli`/`whisper-server` 1.9.1 (Homebrew), ffmpeg, Ollama.

## Data And Network
- Local only. Transcripts in the local history store; settings in UserDefaults.
- Network: model download (M3 onboarding), Sparkle update check (M3). Nothing else.
