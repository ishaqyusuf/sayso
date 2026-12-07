# M5: Windows hotkey hook, WASAPI mic and whisper.cpp

## Purpose
Windows equivalent of the core loop.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M5 (epic: [M5: Windows version](2026-12-07-m5-windows.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M5

## Checklist
- [ ] Choose shell tech (C#/WinUI or Rust)
- [ ] Low-level keyboard hook (double-tap Ctrl or configurable key)
- [ ] WASAPI capture to 16 kHz mono
- [ ] whisper.cpp builds (CPU / CUDA / Vulkan) with the same ggml models
- [ ] Port StreamingTranscriber logic (LocalAgreement-2)

## Done When
- Live dictation works in common Windows apps.

## References
- `../decisions/0001-native-swift-over-electron-tauri.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
