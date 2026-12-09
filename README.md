<p align="center">
  <img src="design/icon/svg/sayso-app-icon.svg" width="140" height="140" alt="Sayso app icon: a text caret inside a sound wave">
</p>

<h1 align="center">Sayso</h1>

<p align="center">
  <b>Double-tap ⌘. Talk. Watch your words type themselves.</b><br>
  Free, open-source voice dictation for macOS that runs Whisper entirely on your Mac.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-black?logo=apple" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Apple%20Silicon-recommended-orange" alt="Apple Silicon recommended">
  <img src="https://img.shields.io/badge/100%25-offline-brightgreen" alt="100% offline">
  <a href="https://github.com/ishaqyusuf/sayso/stargazers"><img src="https://img.shields.io/github/stars/ishaqyusuf/sayso?style=flat&logo=github" alt="GitHub stars"></a>
</p>

<p align="center">
  <a href="https://sayso-mac.vercel.app"><b>Website</b></a> ·
  <a href="#install-from-source">Install</a> ·
  <a href="#how-it-feels">How it feels</a> ·
  <a href="#privacy">Privacy</a> ·
  <a href="#roadmap">Roadmap</a>
</p>

---

Your Mac has an M-series chip that can run a speech model faster than you can talk. Somehow the popular move is still to stream your voice to someone's server and pay monthly for the privilege.

Sayso puts the model on your machine instead. It lives in the menu bar. Double-tap ⌘ in any app, start talking, and confirmed words are typed at your cursor **while you are still speaking**. Double-tap ⌘ again and you're done. There's no account to create and no plan to pick. Your audio stays on your Mac.

> **Status:** early and honest about it. Today you build Sayso from source (about five minutes and two scripts). A signed, notarized download is on the [roadmap](#roadmap).

## How it feels

1. **Double-tap ⌘** in Slack, Mail, Notes, your editor, a browser text box, wherever the cursor is.
2. **Talk.** A small HUD shows a level meter, a timer, and your words as Whisper hears them.
3. **Words land at the cursor** as soon as they're confirmed, about 1.5 seconds behind your voice.
4. **Double-tap ⌘** to finish. Changed your mind? **Esc** throws the whole thing away.

On an M1 Max, Sayso transcribes 30 seconds of speech in 0.7 seconds. You will run out of things to say before it runs out of breath.

## Features

- **Live typing at the cursor.** Words appear in the app you're using while you talk, using a LocalAgreement-2 streaming loop: a word is typed only once two Whisper passes agree on it, so the text you see doesn't get rewritten under you.
- **Or paste at the end.** Prefer one clean drop? Turn off live typing and Sayso pastes the full transcript when you stop.
- **Whisper large-v3-turbo on your GPU.** Embedded [whisper.cpp](https://github.com/ggml-org/whisper.cpp) with Metal, `large-v3-turbo` quantized to q5_0, loaded once and kept warm.
- **Silence stays silent.** Silero VAD skips the quiet bits, which stops Whisper from inventing sentences out of room noise.
- **Custom vocabulary.** Teach it the names, products and jargon you say all day (`Turborepo`, `Supabase`, your coworker's surname).
- **Language picker.** Auto-detect, or pin one of 15 languages including English, Arabic, French, Spanish, Hausa, Yoruba, Hindi, Chinese and Japanese.
- **History window.** Your last 500 dictations, searchable, saved locally. The five most recent sit in the menu; click one to copy it.
- **Secure fields handled.** If you're in a password field or an app with Secure Keyboard Entry on, Sayso won't type there. It copies the text to your clipboard and tells you so.
- **Left, right or either ⌘.** Pick which Command key does the double-tap.
- **Start and stop sounds** and **launch at login**, both optional.

## Why this exists

Cloud dictation tools such as Wispr Flow are good at what they do, and what they do is send your voice to a server and bill you every month. Browser extensions such as VoiceIn only work inside the browser. Apple Dictation is built in, but you don't get to choose the model, the vocabulary or how text lands.

Sayso is the option for people who want all of it local:

| | Sayso | Cloud dictation apps |
|---|---|---|
| Where your audio goes | Stays on your Mac | Uploaded for transcription |
| Price | Free, MIT licensed | Usually a subscription |
| Account | None | Usually required |
| Needs internet | Only for the one-time setup download | Every time you talk |
| Source code | [Right here](Sayso) | Usually closed |

## Privacy

This is the short version, and it's the whole version:

- Speech recognition runs on your Mac through whisper.cpp. Audio is never uploaded.
- The app makes no network requests at all, so there are no analytics and no update checks. The only network client in the codebase is an optional `whisper-server` engine that `sayso-cli` can use for testing, and the app doesn't wire it up. The one-time downloads happen in `scripts/bootstrap.sh`, when you fetch the whisper.cpp framework and the model files.
- Transcripts are stored in `~/Library/Application Support/Sayso/history.json` and nowhere else. Delete entries in the History window, or delete the file.
- Sayso only listens between your first double-tap and your second (or Esc).

Don't take our word for it. The microphone code is in [`Sayso/Audio`](Sayso/Audio), and the whole app is about 3,000 lines of Swift.

## Install from source

### What you need

- macOS 14 Sonoma or later. Apple Silicon recommended (whisper.cpp uses Metal).
- [Xcode](https://apps.apple.com/app/xcode/id497799835) (the full app, not just the Command Line Tools).
- [Homebrew](https://brew.sh). The bootstrap script uses it to install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if you don't have it.
- About 700 MB of disk for models, and an internet connection for the one-time download.

### 1. Clone and bootstrap

```bash
git clone https://github.com/ishaqyusuf/sayso.git
```

```bash
cd sayso && scripts/bootstrap.sh
```

`bootstrap.sh` does three things, and skips anything that's already there:

- installs `xcodegen` with Homebrew if it's missing
- downloads the prebuilt whisper.cpp xcframework (release `b5907`, override with `WHISPER_TAG=...`) into `Vendor/`
- downloads the models into `~/Library/Application Support/Sayso/models/`: `ggml-large-v3-turbo-q5_0.bin` (~574 MB, the default), `ggml-base.bin` (~148 MB, a smaller fallback) and `ggml-silero-v5.1.2.bin` (the VAD, under 1 MB)

### 2. Build, sign, install, launch

```bash
scripts/run.sh
```

This generates the Xcode project, builds a Release build, installs it to `~/Applications/Sayso.app` and opens it. Look for the caret-and-wave icon in your menu bar.

About signing: `run.sh` signs with your **Apple Development** certificate if you have one, then any other valid code-signing identity, and falls back to ad-hoc signing. A stable identity matters because macOS ties Microphone and Accessibility permissions to the signature. With ad-hoc signing, macOS may forget those permissions after every rebuild. A free Apple ID added in Xcode → Settings → Accounts gives you an Apple Development certificate. To force a specific identity:

```bash
SAYSO_SIGN_IDENTITY="Apple Development: Your Name (TEAMID)" scripts/run.sh
```

`CONFIG=Debug scripts/run.sh` builds a Debug build instead.

### 3. Grant two permissions

Sayso needs exactly two, and it asks for both:

1. **Accessibility** lets Sayso see the ⌘⌘ shortcut and type into other apps. Until it's granted, the menu shows **⚠️ Grant Accessibility to enable ⌘⌘…**. Click it, then switch Sayso on in **System Settings → Privacy & Security → Accessibility**.
2. **Microphone** is requested the first time you dictate (or use **Settings… → Permissions → Grant…**).

Then open **Settings… → Permissions** and hit **Re-check**. The first launch also loads the model into memory, so give the menu a moment if it says "Loading model…".

Now double-tap ⌘ and say something nice.

## Settings

Open **Settings…** from the menu-bar icon.

| Setting | What it does | Default |
|---|---|---|
| Trigger | Double-tap either ⌘, the left ⌘ only, or the right ⌘ only | Either ⌘ |
| Type words live while I speak | On: confirmed words type as you talk. Off: the full transcript is pasted when you stop | On |
| Play start/stop sounds | A sound when listening starts and stops | On |
| Launch at login | Start Sayso when you log in | Off |
| Language | Auto-detect, or one of 15 fixed languages | Auto-detect |
| Model | Any `ggml-*.bin` model in the models folder | `ggml-large-v3-turbo-q5_0.bin` |
| Custom words | Names, products and jargon to bias Whisper toward | Empty |

Want a different Whisper model? Drop any whisper.cpp `ggml-*.bin` file into `~/Library/Application Support/Sayso/models/` and it shows up in the Model picker.

## How it works

```mermaid
flowchart LR
    A["Double-tap ⌘<br/>HotkeyMonitor"] --> B["Microphone<br/>AudioRecorder<br/>16 kHz mono"]
    B --> C["StreamingTranscriber<br/>LocalAgreement-2 + Silero VAD"]
    C <--> D["WhisperCppEngine<br/>whisper.cpp · Metal"]
    C -- "confirmed words" --> E["TextInserter<br/>typed at your cursor"]
    C -- "tentative words" --> F["HUD"]
    C -- "final text" --> G["History<br/>(local JSON)"]
```

- **HotkeyMonitor** watches for a quick double-tap of ⌘ on its own (and Esc while you're dictating).
- **AudioRecorder** captures the mic and resamples to the 16 kHz mono Whisper expects.
- **StreamingTranscriber** re-transcribes a sliding window about every half second. A word is confirmed once two consecutive passes agree on it (LocalAgreement-2). Confirmed audio is trimmed off the window and the confirmed text is passed back to Whisper as context, so long dictations stay fast.
- **WhisperCppEngine** runs whisper.cpp with Metal and keeps the model warm between sessions.
- **TextInserter** types confirmed words with synthetic keystrokes, pastes through the clipboard (then restores it) in paste-at-end mode, and falls back to clipboard-only when secure input is on.

The longer tour, with threading rules and interfaces, is in [`.brain/system/architecture.md`](.brain/system/architecture.md).

## `sayso-cli`: the engine without the app

`sayso-cli` is a headless harness that runs the same engine code on audio files. It needs no microphone, no permissions and no UI, which makes it the fastest way to test a change to the transcriber.

```bash
xcodebuild -project Sayso.xcodeproj -scheme sayso-cli -configuration Release -derivedDataPath build/engine CODE_SIGNING_ALLOWED=NO build
```

(Run `xcodegen generate` first if you haven't run `scripts/run.sh` yet.) The binary lands in `build/engine/Build/Products/Release/sayso-cli`.

```text
sayso-cli selftest
sayso-cli transcribe <audio> [--model path] [--lang xx] [--prompt text] [--server url]
sayso-cli live <audio> [--speed 1.0] [--model path] [--lang xx] [--prompt text] [--server url]
                       [--vad path|none] [--quiet]
```

- `selftest` runs deterministic checks of the text utilities and the streaming logic against a scripted fake engine. No model required.
- `transcribe` does one batch pass over a file. Any format AVFoundation reads works (WAV, M4A, MP3 and friends).
- `live` feeds the file through `StreamingTranscriber` as if you were speaking it, so you can watch words get confirmed. `--speed 2` plays it twice as fast.
- `--server` points at your own `whisper-server` instead of the embedded engine.
- `--lang` defaults to `en` here. Pass `--lang auto` to auto-detect.

## Troubleshooting

**Double-tapping ⌘ does nothing.**
Sayso needs Accessibility to see the shortcut. Check **System Settings → Privacy & Security → Accessibility**. If Sayso is listed and on but still deaf, you probably rebuilt with ad-hoc signing and macOS no longer recognizes it: remove Sayso from the list with the − button, add `~/Applications/Sayso.app` again, then **Settings… → Permissions → Re-check**. A stable signing identity (see [step 2](#2-build-sign-install-launch)) stops this from happening again.

Also check Siri. If its keyboard shortcut is set to press a Command key twice, the two will fight over the same keys. Change Siri's keyboard shortcut in System Settings, or set Sayso's trigger to the left or right ⌘ only.

**I can't find the menu-bar icon.**
On a MacBook with a notch and a crowded menu bar, macOS hides overflowing icons behind the notch, and Sayso may be one of them. Quit a few menu-bar apps, rearrange icons by ⌘-dragging them, or use a menu-bar manager such as Ice or Bartender. Dictation still works while the icon is hidden: ⌘⌘ doesn't care where the icon is.

**My text went to the clipboard instead of being typed.**
The HUD said "Secure input is on — text copied to clipboard". That means you were in a password field or an app with **Secure Keyboard Entry** on, which blocks typed input from other apps by design. Press ⌘V to paste. In Terminal it's under **Terminal → Secure Keyboard Entry**; iTerm2 has the same option in its app menu. Password managers can occasionally leave secure input switched on, and quitting the app that holds it fixes that. Every dictation is also saved in **History…**.

**"Didn't catch anything."**
Sayso heard no speech. Make sure Microphone access is granted (**Settings… → Permissions**) and that the right input device is selected in **System Settings → Sound → Input**.

**The menu says "Loading model…".**
The model loads once at launch and stays in memory. Give it a few seconds. If it never finishes, check that `scripts/bootstrap.sh` completed and the models are in `~/Library/Application Support/Sayso/models/`.

## Roadmap

- [x] Menu-bar app, double-tap ⌘ to start and stop, Esc to cancel
- [x] Live typing with whisper.cpp (Metal) and LocalAgreement-2
- [x] Silero VAD, custom vocabulary, language picker
- [x] History window, paste-at-end mode, secure-input clipboard fallback
- [x] `sayso-cli` engine harness
- [ ] Signed and notarized DMG with auto-updates (Sparkle)
- [ ] First-run onboarding with in-app model download
- [ ] Website
- [ ] Chrome extension that talks to the local app over Native Messaging, so the browser gets the same local Whisper
- [ ] Voice commands ("new line", "delete that")
- [ ] Optional local AI cleanup through Ollama, off by default and still offline
- [ ] Windows

The full plan lives in [`docs/PLAN.md`](docs/PLAN.md).

## Contributing

Bug reports, fixes and ideas are welcome. Open an issue first for anything big.

- The Xcode project is generated by [XcodeGen](https://github.com/yonaskolb/XcodeGen) from [`project.yml`](project.yml). Don't commit `Sayso.xcodeproj`; change `project.yml` and run `xcodegen generate`.
- `scripts/run.sh` is the build-install-launch loop. `sayso-cli selftest` is the quick check for engine changes.

```text
Sayso/
├── App/       menu bar, settings, HUD, history, wiring
├── Audio/     microphone capture and resampling
├── Engine/    whisper.cpp engine, StreamingTranscriber, VAD, text utilities
├── System/    ⌘⌘ hotkey, text insertion, permissions
├── Shared/    Contracts.swift: the interfaces between modules
└── Resources/ Info.plist, app icon, menu-bar glyphs
Tools/sayso-cli/   headless engine harness
scripts/           bootstrap.sh, run.sh
design/icon/       icon sources and exports
docs/PLAN.md       the original build plan
.brain/            project memory: architecture, features, decisions, tasks
```

Sayso is built with AI coding agents alongside humans, so the project keeps its memory in [`.brain/`](.brain/BRAIN.md): architecture, feature specs, decision records and task state. [`AGENTS.md`](AGENTS.md) is the rulebook for agents (and a decent onboarding doc for people). If your change affects behavior, update the matching `.brain/` file in the same PR. Interfaces in [`Sayso/Shared/Contracts.swift`](Sayso/Shared/Contracts.swift) are shared between modules, so change them deliberately and update [`.brain/api/contracts.md`](.brain/api/contracts.md) with them.

## Credits

- [whisper.cpp](https://github.com/ggml-org/whisper.cpp) by Georgi Gerganov and contributors, the engine that makes on-device Whisper fast.
- [Whisper](https://github.com/openai/whisper) by OpenAI, the speech recognition model.
- [Silero VAD](https://github.com/snakers4/silero-vad), the voice activity detector, used through whisper.cpp's VAD support.
- The LocalAgreement streaming policy comes from the [whisper_streaming](https://github.com/ufal/whisper_streaming) research by Macháček et al.

## License

[MIT](LICENSE). Use it, fork it, ship it.

---

<p align="center">
  <b>⭐ Star it.</b><br>
  If Sayso just saved you a subscription, a star tells other people it's worth the five-minute build.<br>
  <a href="https://github.com/ishaqyusuf/sayso">github.com/ishaqyusuf/sayso</a>
</p>
