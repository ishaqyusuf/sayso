# Feature: Double-Tap ⌘ Trigger

## Purpose
The global gesture that starts and stops dictation in any app without colliding with normal shortcuts.

## How To Use
- Update when timing, modes or key options change. Contract: `HotkeyMonitoring` / `TriggerKey` in `Contracts.swift`.

## Behavior
- Fires only when ⌘ is pressed and released twice **by itself** (no other key in between), with both taps within ~300 ms. ⌘C, ⌘V etc. never trigger it.
- **Start:** double-tap ⌘. **Stop and finish:** double-tap ⌘ again (single tap optional later). **Cancel:** Esc, honoured only while `isSessionActive`.
- `triggerKey`: `either`, `left` or `right` ⌘ (right-only is the safe default if Siri conflicts).
- Later (M2): hold-to-talk (hold right ⌥ or Fn, release to insert), custom hotkey.

## Implementation Notes
- `NSEvent.addGlobalMonitorForEvents(.flagsChanged)` or `CGEventTap`; needs Accessibility, maybe Input Monitoring. `start()` returns false without permission.
- State machine: track ⌘-down/up timestamps; reset on any other key or modifier.
- Unit-test the state machine with synthetic timestamps.

## Conflicts
- macOS "Press either Command key twice" (Type to Siri/Siri shortcut): disable in System Settings → Apple Intelligence & Siri, or default to right ⌘.
- Secure Keyboard Entry in terminals can hide key events from global monitors.

## Tasks
- `../tasks/2026-12-07-m1-double-tap-command-hotkey.md`
