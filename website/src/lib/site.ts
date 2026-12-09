/** Canonical public URL (Vercel production alias). */
export const SITE_URL = "https://sayso-mac.vercel.app";
export const SITE_TITLE = "Sayso: free, offline voice dictation for macOS";
export const SITE_DESCRIPTION =
  "Double-tap ⌘, talk, watch it type. Sayso runs Whisper on your Mac and types your words at the cursor about 1.5 seconds behind your voice. Free and open source (MIT). Your voice never leaves your Mac.";

export const INSTALL_COMMANDS = [
  { cmd: "git clone https://github.com/ishaqyusuf/sayso" },
  { cmd: "cd sayso" },
  { cmd: "scripts/bootstrap.sh", note: "# xcodegen, whisper.cpp framework, models" },
  { cmd: "scripts/run.sh", note: "# build, sign locally, install to ~/Applications, launch" },
] as const;

export const SPECS = [
  { num: "0.7", unit: "s", text: "to transcribe 30 seconds of speech with Whisper large-v3-turbo on an M1 Max" },
  { num: "~1.5", unit: "s", text: "from a spoken word to the same word typed at your cursor, with live typing on" },
  { num: "0", unit: "bytes", text: "of audio or text sent anywhere while you dictate" },
  { num: "15", unit: "+ auto", text: "languages in the picker, or let Whisper detect which one you’re speaking" },
] as const;

export const FEATURES = [
  ["Live typing", "Confirmed words are typed at the cursor while you talk, about 1.5 s behind your voice. Words already typed stay put."],
  ["Paste when you finish", "Turn live typing off and Sayso inserts the whole transcript in one go when you double-tap ⌘ again."],
  ["HUD capsule", "A small pill at the bottom of the screen with five level bars, your latest words and a timer. It never takes focus from the app you’re typing in."],
  ["Any text field", "Slack, Mail, VS Code, Notes, browser forms. Password and other secure-input fields are the exception, because macOS blocks synthetic typing there."],
  ["Whisper on Metal", "Whisper large-v3-turbo (q5_0) through whisper.cpp, running on the GPU. 30 s of speech transcribes in 0.7 s on an M1 Max."],
  ["Pauses stay quiet", "Silero VAD skips silence before Whisper hears it, so a breath between sentences doesn’t turn into invented text."],
  ["Custom vocabulary", "Add the names, products and jargon you say often. Sayso hands them to Whisper as a prompt, which nudges it toward your spelling."],
  ["15 languages + auto", "English, Arabic, French, Spanish, German, Portuguese, Italian, Turkish, Urdu, Hindi, Hausa, Yoruba, Swahili, Chinese and Japanese, or auto-detect."],
  ["History", "Recent transcripts with copy and delete, so a dictation that landed in the wrong window isn’t lost."],
  ["Stays out of the way", "Menu-bar only, with optional launch at login and optional start and stop sounds."],
] as const;

export const COMPARISON = [
  ["Where your audio is processed", "On your Mac", "Usually on the provider’s servers"],
  ["Works offline", "Yes, after the one-time model download", "Usually not"],
  ["Account", "None", "Usually required"],
  ["Cost", "Free", "Often a subscription"],
  ["Source code", "Open, MIT licence", "Usually closed"],
] as const;

export const ROADMAP = [
  { done: true, title: "Mac app, built from source", text: "Everything on this page works today." },
  { done: false, title: "Signed, notarized download", text: "A DMG you can open without Xcode, with Sparkle auto-updates." },
  { done: false, title: "Chrome extension", text: "Talks to the Mac app through Chrome Native Messaging, so dictation in the browser stays local." },
  { done: false, title: "Windows", text: "The same local Whisper engine on a PC." },
] as const;

export const FAQ = [
  ["Is Sayso really free?", "Yes. It’s open source under the MIT licence. There’s no paid tier and no account."],
  ["Does it need an internet connection?", "Only once, to download the models (about 720 MB from Hugging Face). After that, dictation works offline."],
  ["Which Macs does it run on?", "macOS 14 Sonoma or later on Apple Silicon. The speed numbers on this page were measured on an M1 Max, so expect different timings on other chips."],
  ["Why is there no download button?", "The signed, notarized DMG isn’t ready yet. For now you build from source with the four commands above. The download is coming."],
  ["Can it type into password fields?", "No. macOS blocks synthetic typing in password and other secure-input fields, and Sayso respects that."],
  ["Why does it ask for Accessibility permission?", "To notice the double-tap ⌘ shortcut while you’re in other apps, and to type words at your cursor. Microphone permission covers the recording."],
  ["Will it make up words when I pause?", "Silero VAD detects silence and skips it before Whisper runs, so pauses don’t turn into invented text."],
  ["Can it learn names and jargon?", "Add them to the custom vocabulary in settings. Sayso passes the list to Whisper as a prompt, which makes your spelling more likely."],
] as const;
