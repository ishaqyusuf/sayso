# ADR 0002: Embed whisper.cpp, With an Optional HTTP Server Engine

- Status: Accepted
- Date: 2026-12-07

## Purpose
Record the transcription engine choice and the engine abstraction.

## Context
- Transcription must be on-device, fast on Apple Silicon, and free to redistribute.
- The same engine and model files should work on Windows later.
- The owner already runs `whisper-server` locally and wants to connect to their own setup.

## Decision
- Embed **whisper.cpp** via `whisper.xcframework` (Metal, Core ML optional) in `WhisperCppEngine`. MIT licensed.
- Hide engines behind the `TranscriptionEngine` protocol (`Contracts.swift`); add `HTTPServerEngine` (POST to a user-run `whisper-server`, e.g. `http://127.0.0.1:8080/inference`) as a setting: "Use my own server".
- Default model `ggml-large-v3-turbo-q5_0.bin` (~550 MB); `ggml-base.bin` fallback; ggml `.bin` format only (Python `.pt` files are not usable).

## Alternatives Considered
- **Python Whisper / faster-whisper subprocess:** extra runtime to ship, slower on Apple Silicon, harder to embed.
- **Apple SpeechAnalyzer / SFSpeechRecognizer only:** fewer languages/control; kept as a possible later alternative live engine.
- **Cloud APIs:** violates the offline/private principle.

## Consequences
- Positive: fastest path on M-series, one engine across macOS and Windows, offline.
- Negative: we manage model download/verification (`ModelManager`) and the xcframework vendoring (`Vendor/whisper-xcframework.zip`).
- Follow-up: benchmark models in M0; add VAD (built-in Silero) in M2.

## References
- `docs/PLAN.md` §2, §3; `system/reference-projects.md`
