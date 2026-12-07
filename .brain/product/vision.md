# Vision

## Purpose
Why Sayso exists, who it is for, and the principles that settle product trade-offs.

## How To Use
- Update when positioning, audience or principles change. Owner: product owner.

## Vision
Free, offline, private dictation everywhere. Press a key in any app, talk, and see your words appear live at the cursor, with nothing sent to the cloud and no account.

## Problem
- Cloud dictation tools (Wispr Flow) are paid, need accounts and send audio to servers.
- Browser-only tools (VoiceIn) do not work outside the browser.
- Built-in OS dictation is inconsistent across apps and languages.

## Solution
A native menu-bar app with one global gesture (double-tap ⌘) that works in every app, uses Whisper on-device, and types confirmed words live. Later: Chrome extension and Windows, both sharing the same local engine and models.

## Principles
1. **Private by construction.** On-device only; no analytics by default; model download is the only network use.
2. **Live, not batch.** Words appear while speaking; confirmed text is never retracted.
3. **Works everywhere.** Any text field in any app; graceful fallbacks (paste, clipboard) when typing is blocked.
4. **Free and light.** Tiny always-on footprint, model loaded once and kept warm, free public release.
5. **Never lose text.** History keeps every transcript as a safety net.
6. **Honest about limits.** Say so in the HUD when input is blocked or a model is missing.

## Audience
- Phase 1: the owner (daily driver on an M1 Max).
- Phase 2: privacy-minded Mac users, writers, developers, people who dictate in multiple languages (language list is still an open decision).
- Phase 3: Chrome and Windows users.

## Non-Goals (for now)
- No cloud transcription, accounts, sync or telemetry.
- No Mac App Store distribution (see ADR 0004).
- No mobile app.
- No meeting/long-form recorder; focus is dictation at the cursor.

## Success Criteria
- M1: dictate into Slack, Mail, VS Code, browsers and Notes without touching the terminal.
- Latency: confirmed words appear within ~1–2 s of being spoken on Apple Silicon with the turbo model.
- Public release: a stranger can install, grant permissions, download a model and dictate in under 5 minutes.

## Naming
Working name **Sayso** (bundle prefix `app.sayso`, bundle ID `app.sayso.mac`). Avoid "Whisper"/"Wispr" in the name (trademark confusion).
