# Brand: App icon and menu-bar glyphs

## Purpose
Give Sayso a real app icon and matching menu-bar template glyphs (idle / listening / processing), chosen through a Workshop.

## How To Use
- Update the checklist, progress and evidence here as work happens; move the pointer between ledgers when status changes.
- Decision record: [ADR 0006](../decisions/0006-app-and-menu-bar-icon-caret-wave.md).

## Task
- Status: Done
- Created: 2026-12-07
- Last updated: 2026-12-07
- Source: owner request (icon Workshop, then implement the recommended option; pre-approved)

## Checklist
- [x] Workshop with six distinct directions, each at 1024/128/64/32/16 px plus @1x pixel views, in mock Dock / Finder / Settings / browser contexts, light and dark, with menu-bar states; recommendation recorded
- [x] Recommended direction 01 Caret Wave selected in the Workshop catalog
- [x] Vector masters and generator in `design/icon/` (`icons.js`, `export.mjs`, `build.sh`, `svg/`)
- [x] `AppIcon.appiconset` (16–512 @1x/@2x) with `Contents.json`; `ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon` in `project.yml`
- [x] `MenuBarIdle` / `MenuBarListening` / `MenuBarProcessing` template SVG image sets; `MenuBarIcon` switched from SF Symbols
- [x] HUD level bars tinted to the icon's coral gradient
- [x] Built with `scripts/run.sh`, bundle verified, screenshots taken, Workshop implementation recorded

## Done When
- The running app shows the new icon in Finder and the new glyph in the menu bar, and the work is committed.

## References
- Workshop: `https://workshop.localhost/sayso/brand/app-icon`
- `design/icon/`, `Sayso/Resources/Assets.xcassets/`, `Sayso/App/SaysoApp.swift`, `Sayso/App/HUD.swift`, `project.yml`

## Progress
- 2026-12-07: Workshop published (revisions 01 `a05790d2…`, 02 `e8b4e8e2…`, 03 `45c29376…`, 04 `3855dd1a…`, 05 `e14a8b4e…`, 06 `60c96284…`) and 01 selected. Assets generated, app built, installed and relaunched.

## Blockers
- None.

## Evidence
- `scripts/run.sh`: BUILD SUCCEEDED; the installed app's signature verified.
- `~/Applications/Sayso.app/Contents/Info.plist` has `CFBundleIconName` = `AppIcon` and `CFBundleIconFile` = `AppIcon`. `Contents/Resources/` contains `AppIcon.icns` and `Assets.car`. `assetutil --info` lists `AppIcon` (Icon Image + MultiSized Image) and the three `MenuBar*` vectors with `Template Mode: template`.
- Screenshots in `design/icon/screenshots/`:
  - `finder-applications.png`: Finder icon view of `~/Applications`. The icon renders normally on macOS 26 and is not boxed in.
  - `menubar-live-idle.png`: the live status item captured from the window server.
  - `menubar-states.png`: the live item, plus the bundle's compiled template images rendered in light and dark menu bars for all three states.
- Note: on the owner's MacBook the status item sits under the notch (x ≈ 781 pt), because many other menu-bar items are running, so it is not visible on screen there. The live capture uses the item's window directly. The listening state was not triggered live, to avoid typing dictation into the owner's active app.
