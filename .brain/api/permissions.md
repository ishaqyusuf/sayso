# API Permissions

## Purpose
Documents authorization. There are no user accounts or server roles; "permissions" here means macOS privacy permissions and, later, who may talk to the local Native Messaging host.

## How To Use
- Update when a new OS permission, entitlement or allowed caller is introduced.

## macOS Permissions
| Permission | Why | Needed by | Notes |
|---|---|---|---|
| Microphone | record speech | AudioRecorder | `NSMicrophoneUsageDescription`: "Sayso listens only while you dictate. Audio is transcribed on this Mac and never leaves it." |
| Accessibility | global key monitoring, synthetic keystrokes/paste, AX fallback | HotkeyMonitor, TextInserter | `HotkeyMonitoring.start()` returns false when missing. Grant is tied to the code signature: use a stable signing identity. |
| Input Monitoring | maybe required for a `CGEventTap` on recent macOS | HotkeyMonitor | Detect and guide in onboarding. |
| Network (outgoing) | model download, Sparkle | ModelManager, Sparkle | M3 only. |

## Entitlements / Signing
- Hardened runtime currently disabled; enable for notarization (M3) with audio-input entitlement.
- Not sandboxed (required for posting keystrokes into other apps; see ADR 0004).

## Future: Native Messaging Allow-List (M5b)
- The native host manifest lists `allowed_origins` containing only Sayso's published Chrome extension ID; no other origin may connect.
- The host only listens on stdio (no open port); if a localhost socket is ever used it binds to 127.0.0.1 with a per-install token.

## Roles
- None. Single local user.
