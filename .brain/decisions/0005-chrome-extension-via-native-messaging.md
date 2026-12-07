# ADR 0005: Chrome Extension Talks to the Local App via Native Messaging

- Status: Accepted (direction); protocol details Proposed
- Date: 2026-12-07

## Purpose
Record how the planned Chrome extension (similar to VoiceIn) keeps transcription local.

## Context
- Goal: a mic button and shortcut in any web text field with live text, free, and still 100% local.
- VoiceIn-style extensions normally use cloud transcription; Sayso's differentiator is on-device Whisper.
- Chrome extensions cannot run whisper.cpp at the quality/speed of the native app.

## Decision
- The extension communicates with the installed Sayso app through **Chrome Native Messaging** (a native host binary registered via a host manifest, `allowed_origins` limited to Sayso's extension ID). A localhost socket is the fallback only if Native Messaging proves unworkable.
- The app does the transcription and streams `LiveUpdate`-style events (`newlyConfirmed`, `tentative`) back; the extension inserts confirmed text and greys the tail.
- If the app is not installed, the extension's onboarding sends the user to the download page.
- Published free on the Chrome Web Store alongside the public Mac release (M5b).

## Alternatives Considered
- **WASM whisper in the extension:** heavy, slow, large model download inside the browser.
- **Localhost HTTP/WebSocket server in the app:** exposes a port to any local page/process; needs token auth and CORS care.
- **Cloud API:** violates the privacy principle.

## Consequences
- Positive: audio and transcripts stay on the machine; shares models and the engine with the app.
- Negative: requires the Mac app installed; Native Messaging host install/registration per browser; Chrome only at first.
- Follow-up: decide who captures audio (extension `getUserMedia` vs the app); define the message protocol in `api/contracts.md`.

## References
- `product/roadmap.md` M5b; `api/contracts.md`; `system/reference-projects.md` (VoiceIn)
