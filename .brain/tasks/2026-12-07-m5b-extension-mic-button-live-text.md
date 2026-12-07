# M5b: Chrome extension mic button and shortcut with live text

## Purpose
Manifest V3 extension adding a mic button/shortcut to web text fields with live text insertion.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Milestone: M5b (epic: [M5b: Chrome extension (with the public release)](2026-12-07-m5b-chrome-extension.md)).

## Task
- Status: Backlog
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: `docs/PLAN.md` §4 M5b

## Checklist
- [ ] Content script finds the focused editable (inputs, textareas, contenteditable)
- [ ] Mic button and keyboard shortcut
- [ ] Insert `newlyConfirmed`, render `tentative` greyed
- [ ] Test on Gmail, Google Docs, ChatGPT

## Done When
- Live dictation works in the target sites with the app running.

## References
- `extension/` (to be created)
- `../decisions/0005-chrome-extension-via-native-messaging.md`

## Progress
- (none recorded yet)

## Blockers
- None known.

## Evidence
- (tests run, screenshots, benchmark numbers go here)
