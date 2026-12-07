# AI Rules

## Purpose
Extra working rules for AI agents contributing to Sayso. Complements `../AI_PROMPT_RULES.md`.

## How To Use
- Read before editing code. Update when the team learns a recurring pitfall.

## Rules
- Only edit files in the module you own; other agents write in neighbouring folders at the same time.
- Do not edit `Sayso/Shared/Contracts.swift` without coordinating; mention any contract change in `api/contracts.md`.
- Do not `git init`, commit, create worktrees or restructure the folder unless asked.
- Do not move or delete `docs/PLAN.md`, `Vendor/`, or model files.
- Never type tentative text; only `newlyConfirmed` goes to `TextOutput.type`.
- Do not add dependencies (Swift packages, binaries) without noting them in `system/tech-stack.md` and, if durable, an ADR.
- Do not add network calls, analytics or crash reporters that send data off-device.
- Verify claims: build with `xcodegen && xcodebuild` and test engine behaviour with `sayso-cli` before reporting done.
- Prefer small, reviewable changes; keep the in-progress task file updated with evidence.

## Known Pitfalls
- Ad-hoc signing resets the Accessibility grant on each rebuild: use a stable identity.
- Siri "press Command twice" can swallow the trigger; check System Settings.
- Secure Keyboard Entry / password fields block synthetic input; detect and fall back.
- Python `.pt` Whisper models are not usable by whisper.cpp; use ggml `.bin`.
- Auto language detection on short audio can misfire; allow a fixed language.

## Definition Of Done
- Builds; relevant checks run; behaviour verified or the gap stated.
- Brain docs updated (feature, architecture, ADR, task as needed) or an explicit "no update required" note.
