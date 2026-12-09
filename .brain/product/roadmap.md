# Product Roadmap

## Purpose
Milestones M0–M5 with scope and exit criteria. Source: `docs/PLAN.md` §4. Task-level status lives in `tasks/`; this file is the product view.

## How To Use
- Update scope when a milestone changes. Task state changes go to the dedicated task files and ledgers, not here.
- Each milestone links to its epic task file.

## Overview
| Milestone | Goal | Status | Epic |
|---|---|---|---|
| M0 | Prep: models, benchmark, signing | Pre-work | [m0](../tasks/2026-12-07-m0-prep.md) |
| M1 | Personal MVP: use it everywhere, live typing | In progress | [m1](../tasks/2026-12-07-m1-personal-mvp.md) |
| M2 | Daily-driver polish | Backlog | [m2](../tasks/2026-12-07-m2-daily-driver-polish.md) |
| M3 | Free public Mac release + website | Backlog | [m3](../tasks/2026-12-07-m3-public-mac-release.md) |
| M4 | Advanced mode extras (optional) | Backlog | [m4](../tasks/2026-12-07-m4-advanced-mode.md) |
| M5b | Chrome extension (with the public release) | Backlog | [m5b](../tasks/2026-12-07-m5b-chrome-extension.md) |
| M5 | Windows version | Backlog | [m5](../tasks/2026-12-07-m5-windows.md) |

## M0 — Prep
- Download ggml models (`large-v3-turbo-q5_0`, `base`) to the models folder.
- Benchmark speed/accuracy with the owner's voice and languages (`whisper-cli … -l auto`).
- Check the Siri "Command twice" conflict; set up a stable signing identity; confirm the name.
- Exit: model files present, benchmark notes recorded, signing works.

## M1 — Personal MVP: "I can use it everywhere"
- Menu-bar app (no Dock icon), launch at login.
- Double-tap ⌘ start/stop, Esc cancel.
- Record → live whisper.cpp (Metal) streaming → confirmed words typed live at the cursor.
- HUD with mic level and tentative (unconfirmed) words.
- Hard-coded model path and language (auto or fixed).
- Exit: dictation works in Slack, Mail, VS Code, browsers and Notes with no terminal.

## M2 — Daily-driver polish
- Settings: hotkey mode (double-tap / hold-to-talk / custom), stop behavior, language, model picker.
- History window (last N transcripts, copy / re-insert).
- Custom vocabulary passed as Whisper's initial prompt.
- VAD silence trimming; long recordings via chunking.
- Start/stop sounds/haptics; errors in the HUD.
- "Use my own server" engine option (HTTPServerEngine).
- Exit: owner uses it daily without friction.

## M3 — Free public Mac release (~1 week)
- Onboarding: permissions → model choice (Small/Balanced/Best) → download with progress and SHA-256 → test dictation.
- Model hosting (own CDN/R2/GitHub Releases or Hugging Face).
- Apple Developer Program: Developer ID signing, notarization, DMG.
- Sparkle auto-updates.
- Privacy statement (no audio leaves the device; no analytics by default).
- Website: landing page, download, setup guide, FAQ, changelog.
- Exit: a stranger can download, install and dictate.

## M4 — Advanced mode extras (optional, any time after M2)
- Voice commands ("new line", "new paragraph", "period", "delete that").
- Optional local AI clean-up via Ollama (off by default, still offline).
- Per-app profiles (e.g. code mode in editors).

## M5b — Chrome extension (with the public release)
- Mic button + shortcut in any web text field with live text.
- Stays local: extension ↔ installed Sayso app over Chrome Native Messaging; the app transcribes. If the app is missing, send the user to the download page.
- Onboarding/setup page (install app, grant mic, language, try it).
- Publish free to the Chrome Web Store. See ADR 0005.

## M5 — Windows
- Low-level keyboard hook (double-tap Ctrl or configurable), WASAPI mic, whisper.cpp (CPU/CUDA/Vulkan), `SendInput`.
- Installer (MSIX or Inno Setup) + code signing; model download on first run.
- Added to the same website.

## Open Decisions (from PLAN §6)
- Stop gesture: double-tap ⌘ again vs a single ⌘ tap (default currently: double-tap again; configurable later).
- Languages dictated (sets default model/language).
- GitHub remote timing (local git repo exists since 2026-12-07; no remote yet).

## Risks
See `system/architecture.md` (Risks section): accidental triggers, clipboard clobbering, secure input fields, first-run model size, memory, language auto-detect on short clips.
