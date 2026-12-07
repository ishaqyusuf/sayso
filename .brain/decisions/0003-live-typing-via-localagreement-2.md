# ADR 0003: Live Typing via LocalAgreement-2 Confirmed-Word Typing

- Status: Accepted
- Date: 2026-12-07

## Purpose
Record how text appears live without ever needing to be deleted.

## Context
- Core requirement: words must type at the cursor while the user speaks.
- Whisper is not natively streaming; hypotheses for the tail of a window change between passes.
- Synthetic backspacing in arbitrary apps is unreliable.

## Decision
- `StreamingTranscriber` re-transcribes a sliding window every ~0.5–1 s.
- Apply **LocalAgreement-2** (from whisper_streaming): a word is confirmed when two consecutive passes agree on it. Only confirmed words are typed (`LiveUpdate.newlyConfirmed`); the unconfirmed tail (`tentative`) is HUD-only.
- Trim confirmed audio from the window at segment boundaries; pass confirmed text as Whisper's prompt for context.
- On stop, process remaining audio and type the rest. "Insert when finished" paste mode remains as a fallback.

## Alternatives Considered
- **Type tentative text and correct with backspaces:** fragile across apps, flickers, can destroy user edits.
- **Batch after stop:** simplest, but fails the "live" requirement.
- **LocalAgreement-3+:** fewer corrections but more latency; keep n configurable later.
- **Apple SpeechAnalyzer streaming:** possible later alternative engine (macOS 26 only).

## Consequences
- Positive: append-only output, predictable behavior in any app, bounded per-pass cost.
- Negative: confirmed text lags speech by roughly one to two passes; tail words may appear only at stop.
- Follow-up: tune window length, pass interval and prompt carry-over in M1 with real speech; unit-test the agreement logic headlessly with `sayso-cli`.

## References
- `features/live-typing.md`; `docs/PLAN.md` "Live typing"
