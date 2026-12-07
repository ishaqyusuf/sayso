# API Endpoints

## Purpose
Lists HTTP/IPC endpoints Sayso exposes or consumes. Sayso exposes **no public API and runs no server**.

## How To Use
- Add an entry when an endpoint or IPC channel is introduced or consumed. Keep one table row per endpoint.

## Exposed
- None today.
- Planned (M5b): a local **Native Messaging** channel for the Chrome extension (stdio JSON messages, not HTTP). Contract sketch in `contracts.md`.

## Consumed
| Endpoint | Used by | Purpose | When |
|---|---|---|---|
| `POST http://127.0.0.1:8080/inference` (user-run `whisper-server`) | `HTTPServerEngine` | Transcribe a WAV with the user's own server; URL configurable | M2, optional |
| Model host (Hugging Face `ggerganov/whisper.cpp` or own CDN/R2/GitHub Releases) | `ModelManager` | Download ggml models (SHA-256 verified) | M3 onboarding |
| Sparkle appcast URL | Sparkle | Update check | M3 |
| `http://127.0.0.1:11434` (Ollama) | `PostProcessor` | Optional local text clean-up | M4, off by default |

## Rules
- No endpoint ever receives user audio or transcripts from outside the local machine.
- Only loopback endpoints may receive audio/transcripts (user's own whisper-server, Ollama).
