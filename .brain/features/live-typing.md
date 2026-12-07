# Feature: Live Typing

## Purpose
Core requirement: words appear at the cursor while the user is still speaking, never after the fact, and never need deleting.

## How To Use
- Update when the algorithm, thresholds or fallbacks change. Related: ADR 0003, `system/architecture.md`.

## Behavior
- Audio streams in 16 kHz chunks into `LiveTranscriber.append`.
- About every 0.5–1 s the current window is re-transcribed (turbo model on Metal is fast enough).
- **LocalAgreement-2:** a word is confirmed once two consecutive passes agree on it (common prefix of the previous and current hypothesis). Confirmed words are emitted as `LiveUpdate.newlyConfirmed` and typed as keystrokes; they never change.
- The unconfirmed tail is `LiveUpdate.tentative`, shown greyed in the HUD only.
- After audio is confirmed it is trimmed from the window at segment boundaries; confirmed text is passed as Whisper's prompt for context, so each pass stays short however long the user talks.
- On stop, `finish()` processes the remaining audio and delivers the rest as a final `onUpdate` (`tentative = ""`) and returns the full transcript.
- Esc → `cancel()`: discard, no further updates. Text already typed stays (append-only).

## Fallbacks And Settings
- "Insert when finished" mode: paste everything at once (for apps that misbehave with synthetic typing).
- Secure input blocked (`canTypeIntoFocusedApp == false`): copy to clipboard and tell the user in the HUD.
- Later option: Apple `SpeechAnalyzer` (macOS 26) as an alternative live engine.

## Edge Cases
- Spacing: `newlyConfirmed` carries its own leading space so chunks join cleanly.
- Hallucinations on silence: use VAD (M2) and drop repeated/empty passes.
- Language auto-detect on short windows can flip: allow a fixed language.
- Long recordings: window trimming plus prompt carry-over avoid growing latency.
- Overlapping passes: never run two engine calls concurrently on one context.

## Acceptance
- Dictate ≥ 60 s in Slack, Mail, VS Code, a browser and Notes: text appears within ~1–2 s of speech, nothing is retyped or deleted, final text matches the history entry.

## Tasks
- `../tasks/2026-12-07-m1-live-whisper-streaming-typing.md`
