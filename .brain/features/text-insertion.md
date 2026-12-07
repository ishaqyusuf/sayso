# Feature: Text Insertion

## Purpose
How Sayso puts text into whatever app has focus, and what happens when that is not possible.

## How To Use
- Update when an insertion strategy or compatibility finding changes. Contract: `TextOutput` in `Contracts.swift`.

## Strategies
1. **Live typing (default for streaming):** `TextOutput.type(_:)` posts keystrokes (CGEvent unicode strings); no clipboard use.
2. **Paste (fallback / "insert when finished"):** save clipboard → set text → simulate ⌘V → restore clipboard. `paste(_:) -> Bool`.
3. **Accessibility "set selected text":** fallback for apps that reject keystrokes/paste.
4. **Clipboard only:** `copyToClipboard(_:)` when blocked.

## Rules
- Restore the previous clipboard after any paste.
- If `canTypeIntoFocusedApp` is false (password field, Secure Keyboard Entry): do not type; copy to clipboard and show "copied to clipboard" in the HUD.
- History always stores the full transcript so nothing is lost when insertion lands in the wrong place.
- Never type tentative text.

## Compatibility Matrix (fill during M1 testing)
| App | Live typing | Paste | Notes |
|---|---|---|---|
| Slack | ? | ? | |
| Mail | ? | ? | |
| VS Code | ? | ? | |
| Browsers (Chrome/Safari) | ? | ? | |
| Notes | ? | ? | |
| Terminal/iTerm (Secure Keyboard Entry) | ? | ? | expected blocked |

## Tasks
- `../tasks/2026-12-07-m1-live-whisper-streaming-typing.md`
