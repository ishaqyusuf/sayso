# Sayso — Local Voice Dictation — Build Plan

> Working name: **Sayso**. Project folder: `~/Documents/code/sayso`.

**Goal:** Dictate into any app on the Mac. Double-tap ⌘ to start, speak, and **watch the words type themselves live at the cursor** (like dictation in the Claude app), then double-tap ⌘ to stop. Everything is transcribed **on the device** with Whisper: no internet, no account. The Mac version comes first, for the owner's own daily use. Later: a free public release, a download website, a Chrome extension, and a Windows version.

## Live typing (core requirement)

Text must appear *while* speaking, not after the recording ends.

- Audio streams in 16 kHz chunks. About every 0.5–1 s, Whisper re-transcribes the current window (the turbo model on Metal is fast enough for this).
- **LocalAgreement policy:** a word is **confirmed** once two consecutive passes agree on it. Confirmed words are **typed straight into the focused app** as keystrokes and never change, so nothing ever has to be deleted.
- The unconfirmed tail is shown greyed in the floating HUD near the cursor, so feedback is instant.
- Once audio has been confirmed, it is trimmed from the window (at segment boundaries). The confirmed text is passed as Whisper's prompt to keep context. This keeps every pass short, however long you talk.
- On stop: the remaining audio is processed and the rest of the text is typed.
- Fallback setting: "insert when finished" (paste all at once) for apps that misbehave with synthetic typing.
- Option for later: Apple's on-device `SpeechAnalyzer` (macOS 26) as an alternative low-latency live engine.

**Inspiration:** VoiceIn Plus (dictation with formatting and voice commands, browser only) and Wispr Flow (one hotkey that works in every app). This app adds the part neither offers: it runs 100% locally and is free.

---

## 1. What you already have (checked on this Mac)

| Item | Status |
|---|---|
| Hardware | Apple M1 Max, 64 GB RAM: runs the large Whisper models in real time on the GPU (Metal) |
| macOS / Xcode | macOS 26.6, Xcode 27.2, Swift installed |
| whisper.cpp | `whisper-cli` + `whisper-server` 1.9.1 (Homebrew) |
| Python Whisper | `~/.local/bin/whisper`, with `tiny`, `base` and `large-v3-turbo` `.pt` models |
| ffmpeg, Ollama | Installed (Ollama is useful later for optional AI clean-up of the text) |

⚠️ The `.pt` models are for Python Whisper. whisper.cpp needs **ggml `.bin`** models, and none are downloaded yet (only a tiny test model).

---

## 2. Key decisions (recommended)

| Decision | Recommendation | Why |
|---|---|---|
| Mac app tech | **Native Swift / SwiftUI menu-bar app** | Needs global key monitoring, synthetic paste, mic access and a tiny always-on footprint. Native does this best; Electron/Tauri adds weight and friction. |
| Engine | **whisper.cpp embedded** (`whisper.xcframework`, Metal + Core ML) | MIT license, fastest on Apple Silicon. The same engine and model files work on Windows later. |
| Alternate engine | Setting for **"Use my own server"** (HTTP to `whisper-server`, e.g. `http://127.0.0.1:8080/inference`) | Lets you connect to your own local transcription setup; handy for development too. |
| Default model | `ggml-large-v3-turbo-q5_0.bin` (~550 MB) | Near large-v3 accuracy at a fraction of the cost; multilingual. Offer `base`/`small` for weaker machines. |
| Text insertion | Save clipboard → put text → simulate ⌘V → restore clipboard | Works in almost every app. Fallback: Accessibility API "set selected text". |
| Distribution | Outside the App Store: DMG signed with Developer ID + notarized, auto-updates via **Sparkle** | Sandboxed App Store apps can't post keystrokes into other apps. |
| Windows (later) | Separate native shell (C#/WinUI or Rust) reusing whisper.cpp + the same models | Hotkeys and text insertion are platform-specific anyway; share the engine, models and website. |

### The double-tap ⌘ trigger
- Fires only when **⌘ is pressed and released twice by itself** (no other key in between), with both taps within ~300 ms. So ⌘C, ⌘V and the rest never trigger it.
- **Start:** double-tap ⌘. **Stop and insert:** double-tap ⌘ again (or a single tap, configurable). **Cancel:** Esc.
- Add a **hold-to-talk** option (hold right ⌥ or Fn, release to insert). Many people prefer it for short phrases.
- **Conflict to check:** recent macOS can use "Press either Command key twice" for Type to Siri / the Siri shortcut. Turn that off in *System Settings → Apple Intelligence & Siri*, or default the app to **right ⌘ only**.
- Implementation: `NSEvent.addGlobalMonitorForEvents(.flagsChanged)` or a `CGEventTap`. Needs **Accessibility** (and possibly **Input Monitoring**) permission.

---

## 3. How it works

```
Double-tap ⌘
   → HotkeyMonitor detects it
   → Recorder (AVAudioEngine, 16 kHz mono) starts, floating HUD shows mic level + timer
Double-tap ⌘ again
   → Recorder stops → optional VAD trims silence (whisper.cpp has Silero VAD built in)
   → TranscriptionEngine (embedded whisper.cpp OR HTTP server) → text
   → PostProcessor (trim, capitalization, custom-vocabulary prompt, optional LLM clean-up)
   → TextInserter pastes at the cursor, restores the clipboard
   → History stores it (so nothing is ever lost if the paste lands in the wrong place)
```

**Modules:** `HotkeyMonitor`, `AudioRecorder`, `TranscriptionEngine` (protocol: `WhisperCppEngine`, `HTTPServerEngine`), `PostProcessor`, `TextInserter`, `HistoryStore`, `ModelManager` (download/verify/switch models), `SettingsView`, `OnboardingView`, `HUDWindow`.

**Permissions:** Microphone (`NSMicrophoneUsageDescription`), Accessibility (key monitoring + paste). Onboarding walks the user through both.

---

## 4. Milestones

### M0 — Prep (today, ~30–60 min) ← start here
- [ ] Download a ggml model into a fixed folder, e.g. `~/Library/Application Support/Sayso/models/`:
  `ggml-large-v3-turbo-q5_0.bin` and `ggml-base.bin` (fast fallback) from the official `ggerganov/whisper.cpp` Hugging Face repo.
- [ ] Benchmark speed and accuracy with your own voice. Record 10–20 s in your normal speaking style and languages, then:
  `whisper-cli -m <model> -f sample.wav -l auto` → note the time and the errors.
- [ ] Check the Siri "Command twice" conflict in System Settings.
- [ ] In Xcode, sign in with your Apple ID so local builds get a **stable signing identity**. Ad-hoc builds lose the Accessibility permission on every rebuild, which is very annoying.
- [ ] Pick a working name. Avoid "Whisper"/"Wispr" in the name (trademark confusion).

### M1 — Personal MVP (1–2 days): "I can use it everywhere"
- [ ] Menu-bar app (no Dock icon), launch at login
- [ ] Double-tap ⌘ start/stop, Esc cancel
- [ ] Record → **live** whisper.cpp (Metal) streaming → confirmed words typed live at the cursor
- [ ] HUD showing mic level + the tentative (unconfirmed) words
- [ ] Hard-coded model path + language (auto or fixed)
- **Done when:** you can dictate into Slack, Mail, VS Code, browsers and Notes without touching the terminal.

### M2 — Daily-driver polish (2–4 days)
- [ ] Settings: hotkey mode (double-tap / hold-to-talk / custom), stop behavior, language, model picker
- [ ] History window (last N transcripts, copy / re-insert)
- [ ] Custom vocabulary (names, product terms) passed as Whisper's initial prompt
- [ ] VAD silence trimming; support long recordings (chunking)
- [ ] Sounds/haptics on start/stop; errors shown in the HUD
- [ ] "Use my own server" engine option

### M3 — Free public Mac release (≈1 week)
- [ ] Onboarding: permissions, then choose a model (Small / Balanced / Best, with sizes), **download with progress + SHA-256 check**, then a test dictation
- [ ] Host models on your own CDN/R2/GitHub Releases (or pull directly from Hugging Face)
- [ ] Apple Developer Program ($99/yr): Developer ID signing + notarization, DMG
- [ ] Sparkle auto-updates
- [ ] Privacy statement: audio never leaves the device; no analytics by default
- [ ] Website: landing page, download button, setup guide, FAQ (permissions, model sizes), changelog

### M4 — "Advanced mode" extras (optional, any time after M2)
- [ ] Voice commands: "new line", "new paragraph", "period", "delete that"
- [ ] Optional local AI clean-up via **Ollama** (remove "um/uh", fix punctuation, format lists). Off by default, still offline.
- [ ] Per-app profiles (e.g. code mode in editors)

### M5b — Chrome extension (with the public release)
Similar to VoiceIn (the owner's reference: its setup/onboarding page).
- [ ] A mic button and a shortcut in any web text field (Gmail, Docs, ChatGPT, etc.) with live text
- [ ] **Stays local:** the extension talks to the installed Sayso app through Chrome Native Messaging (or a localhost socket), which does the Whisper transcription. If the app isn't installed, the extension sends the user to the download page.
- [ ] Onboarding/setup page: install the app, grant the mic, pick a language, try it out
- [ ] Publish to the Chrome Web Store, free

### M5 — Windows
- [ ] Same flow: low-level keyboard hook (double-tap Ctrl or a configurable key), WASAPI mic, whisper.cpp (CPU / CUDA / Vulkan), `SendInput` paste
- [ ] Installer (MSIX or Inno Setup) + code signing, model download on first run
- [ ] Add it to the same website

---

## 5. Risks and gotchas
- **Accidental triggers:** tune the double-tap window; offer right-⌘-only; make Esc cancel easy.
- **Clipboard clobbering:** always restore the previous clipboard; keep the history as a safety net.
- **Secure input fields** (password boxes, some terminals with "Secure Keyboard Entry") block synthetic input. Detect this and show "copied to clipboard" instead.
- **First-run model download size** (~150 MB to 1.5 GB): offer small/fast options and resumable downloads.
- **Memory:** load the model once and keep it warm. Optionally unload it after N idle minutes.
- **Language:** if you dictate in more than one language, test `-l auto` against a fixed language in M0. Auto-detect on short clips is sometimes wrong.

---

## 6. Decisions needed from you
1. App name (for the bundle ID, website and repo).
2. Stop gesture: double-tap ⌘ again, or a single ⌘ tap?
3. Which languages you dictate in (sets the default model and language).
4. Where the project folder should live (e.g. `~/Documents/code/<name>`), and whether to use a GitHub repo now.
