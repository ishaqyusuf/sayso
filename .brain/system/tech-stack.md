# Tech Stack

## Purpose
Technologies, versions and tooling used by Sayso, with why each was chosen.

## How To Use
- Update when a dependency or tool is added, upgraded or dropped. Keep versions current.

## macOS App
| Layer | Choice | Notes |
|---|---|---|
| Language | Swift (language mode 5.0) | `SWIFT_VERSION: "5.0"` in `project.yml` |
| UI | SwiftUI + AppKit | Menu bar, Settings, Onboarding, HUD panel (AppKit) |
| Min OS | macOS 14.0 | Developed on macOS 26.6 |
| Project gen | XcodeGen | `project.yml`; bundle prefix `app.sayso`, ID `app.sayso.mac` |
| IDE | Xcode 27.2 | Sign in with Apple ID for a stable signing identity |
| App type | `LSUIElement` agent app | No Dock icon; category Productivity |
| Icons | `Assets.xcassets`: `AppIcon` PNG set + `MenuBar*` template SVGs | Generated from `design/icon/` (`build.sh`, headless Chrome); ADR 0006 |
| Audio | AVAudioEngine | 16 kHz mono Float32 |
| Speech engine | whisper.cpp via `Vendor/whisper.xcframework` | Metal (Core ML optional); MIT |
| Default model | `ggml-large-v3-turbo-q5_0.bin` (~550 MB) | `ggml-base.bin` fallback; ggml `.bin`, not Python `.pt` |
| Alt engine | HTTP `whisper-server` | `/inference` endpoint, user-run |
| VAD | whisper.cpp built-in Silero VAD | M2 |
| Global input | `NSEvent` global monitor / `CGEventTap` | Needs Accessibility (+ Input Monitoring) |
| Insertion | CGEvent keystrokes; clipboard + ⌘V; AX set-selected-text fallback | See `features/text-insertion.md` |
| Updates | Sparkle | M3 |
| Distribution | DMG, Developer ID + notarization | Outside App Store (ADR 0004) |
| Hardened runtime | currently `NO` | Must be enabled for notarization in M3 |

## Dev Tools (installed on the owner's Mac)
- `whisper-cli`, `whisper-server` 1.9.1 (Homebrew), Python Whisper with `tiny`/`base`/`large-v3-turbo` `.pt` (not usable by whisper.cpp), ffmpeg, Ollama.
- Optional future: Apple `SpeechAnalyzer` (macOS 26) as an alternative low-latency live engine.

## Later Components
- Website (M3): TanStack Start (static prerender) + React 19, Vite 8, Tailwind v4, bun, TypeScript in `website/`; hosted on Vercel at https://sayso-mac.vercel.app (ADR 0007; chosen at the owner's request over the earlier Next.js assumption).
- Chrome extension (M5b): Manifest V3 + Native Messaging host binary shipped with the app.
- Windows (M5): C#/WinUI or Rust shell, WASAPI, `SendInput`, whisper.cpp (CPU/CUDA/Vulkan), MSIX or Inno Setup.
