# Reference Projects

## Purpose
This file keeps absolute local paths for external repositories used as architecture, implementation, and coding-standard references, plus the external products and projects Sayso learns from.

## How To Use
- Add a line when a new reference is adopted. Note what to borrow from each.

## Local Repository References
- `midday`: `/Users/M1PRO/Documents/code/_kitchen_sink/midday`
- `gnd`: `/Users/M1PRO/Documents/code/_turbo/gnd`
- `school-clerk`: `/Users/M1PRO/Documents/code/school-clerk`
- `halaal-coperative`: `/Users/M1PRO/Documents/code/halaal-coperative`
- `plot-keys`: `/Users/M1PRO/Documents/code/plot-keys`

## Notes
- `midday` is the primary reference for dashboard architecture, UI patterns, page layout, tables, modals, sheets, forms, onboarding, and tRPC usage.
- `gnd` is the reference for the standard notification package system.
- `plot-keys` is the reference for local URL handling, portless/proxy support, and generated links.
- These apply to the future Next.js website, not to the native Swift app.

## Product And Project References (Sayso-specific)
| Reference | What to borrow |
|---|---|
| **VoiceIn Chrome extension / VoiceIn Plus** | Browser dictation with formatting and voice commands; its setup/onboarding page is the model for Sayso's extension onboarding (M5b). Browser-only and cloud-based: the gap Sayso fills. |
| **Wispr Flow** | One hotkey that works in every app; polish bar for the HUD and insertion. Paid, cloud: what Sayso is not. |
| **whisper.cpp** (`ggerganov/whisper.cpp`, MIT) | Engine: `whisper.xcframework`, ggml models on Hugging Face (`ggerganov/whisper.cpp`), `whisper-cli`, `whisper-server`, built-in Silero VAD, Metal/Core ML, streaming example. |
| **whisper_streaming / LocalAgreement** (Macháček et al.) | The LocalAgreement-n policy and sliding-window trimming used by `StreamingTranscriber` (ADR 0003). |
| **Apple SpeechAnalyzer** (macOS 26) | Possible alternative on-device live engine (later). |
| **Sparkle** | Auto-updates for the notarized DMG (M3). |
| **Ollama** | Optional local LLM text clean-up (M4). |

## Local Tooling
- Models folder (planned): `~/Library/Application Support/Sayso/models/`
- `whisper-cli`, `whisper-server` (Homebrew), `~/.local/bin/whisper` (Python).
