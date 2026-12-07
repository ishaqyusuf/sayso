# ADR 0004: Distribute Outside the Mac App Store (Developer ID + Notarization + Sparkle)

- Status: Accepted
- Date: 2026-12-07

## Purpose
Record the distribution channel and what it implies for signing and updates.

## Context
- Sayso posts keystrokes into other apps and monitors global key events; sandboxed App Store apps cannot do this.
- A free public release needs a trusted install and automatic updates.

## Decision
- Ship a **DMG** signed with an Apple **Developer ID** and **notarized** (Apple Developer Program, $99/yr).
- Auto-update with **Sparkle**.
- App is not sandboxed; hardened runtime is enabled for notarization (currently `NO` in `project.yml` during development).
- Use a stable signing identity from the start so the Accessibility grant survives rebuilds.

## Alternatives Considered
- **Mac App Store:** sandbox blocks CGEvent posting and global monitoring.
- **Unsigned/ad-hoc download:** Gatekeeper warnings and lost permissions on every update.
- **Homebrew cask only:** can complement the DMG later, not replace signing.

## Consequences
- Positive: full system access, own release cadence, no review delays.
- Negative: annual fee, notarization pipeline, we host the DMG and models (CDN/R2/GitHub Releases).
- Follow-up: enable hardened runtime + audio-input entitlement; set up appcast and signing keys in M3.

## References
- `docs/PLAN.md` §2, M3; `api/permissions.md`
