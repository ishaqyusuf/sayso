# ADR 0001: Native Swift/SwiftUI Over Electron or Tauri

- Status: Accepted
- Date: 2026-12-07

## Purpose
Record why the Mac app is a native Swift menu-bar app.

## Context
- Needs global key monitoring (double-tap ⌘), synthetic keystrokes/paste into other apps, microphone access, Metal-accelerated Whisper, and a tiny always-on footprint.
- Primary target is Apple Silicon Macs; Windows comes later as a separate shell.

## Decision
Build the Mac app as a native Swift / SwiftUI + AppKit menu-bar (`LSUIElement`) app, generated with XcodeGen. Windows later gets its own native shell that reuses whisper.cpp and the models.

## Alternatives Considered
- **Electron:** heavy memory/disk, global input and accessibility APIs need native add-ons; poor fit for an always-on resident utility.
- **Tauri:** lighter, but still needs substantial native glue for event taps, CGEvent typing, AX and HUD windows; Swift gives these directly.
- **Cross-platform shell from day one:** hotkeys and text insertion are platform-specific anyway; sharing only the engine, models and website is enough.

## Consequences
- Positive: best access to CGEventTap, Accessibility, AVAudioEngine, Metal; small footprint; native feel.
- Negative: Windows is a separate codebase (shared engine/models only); Swift skills required.
- Follow-up: keep engine code free of UI dependencies (`sayso-cli` compiles it standalone) to ease a later port of the logic.

## References
- `docs/PLAN.md` §2; `system/tech-stack.md`
