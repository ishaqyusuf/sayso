# M1: Record → live whisper.cpp streaming → confirmed words typed at the cursor

## Purpose
End-to-end live pipeline: AudioRecorder → StreamingTranscriber (LocalAgreement-2) → TextInserter typing confirmed words.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M1 (epic: [M1: Personal MVP — "I can use it everywhere"](2026-12-07-m1-personal-mvp.md)).

## Task
- Status: In Progress
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M1

## Checklist
- [ ] `AudioRecorder`: AVAudioEngine, 16 kHz mono Float32, chunks to `append` without blocking the audio thread
- [ ] `WhisperCppEngine` (Metal) loads once and stays warm; implements `TranscriptionEngine`
- [ ] `StreamingTranscriber` (`LiveTranscriber`): sliding window, ~0.5–1 s passes, LocalAgreement-2, trim at segment boundaries, prompt carry-over
- [ ] `finish()` flushes the remainder; `cancel()` discards
- [ ] `TextInserter.type` posts confirmed text as keystrokes; paste/clipboard fallbacks; secure-field detection
- [ ] Headless check with `sayso-cli` (batch + simulated-live) on a WAV
- [ ] Fill the compatibility matrix in `../features/text-insertion.md`

## Done When
- Dictating ≥ 60 s types words live (~1–2 s lag), nothing is retyped or deleted, full transcript matches what was typed.

## References
- `Sayso/Audio/`
- `Sayso/Engine/`
- `Sayso/System/`
- `Tools/sayso-cli/`
- `../features/live-typing.md`
- `../decisions/0003-live-typing-via-localagreement-2.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
