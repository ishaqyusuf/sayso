# ADR 0006: App and Menu-Bar Icon: "Caret Wave"

- Status: Accepted
- Date: 2026-12-07

## Purpose
Record Sayso's icon identity (app icon, menu-bar glyphs, accent colour) and how its assets are produced.

## Context
- Sayso needs a macOS app icon (Big Sur+ rounded square with depth) that stays legible from 16 px to 1024 px, plus a monochrome template menu-bar glyph with idle / listening / processing states.
- The same mark will later be the website logo and favicon and the Chrome extension icon (M3, M5b), and should carry over to Windows (M5).
- It must not look like Wispr Flow, VoiceIn or Apple Dictation. Those lean on microphones or generic wave marks.
- The owner asked for a Workshop and pre-approved its recommended option.

## Decision
- Adopt Workshop direction **01 Caret Wave** (`https://workshop.localhost/sayso/brand/app-icon`, revision `a05790d2-597e-434e-879b-19697e5ca89f`). It is a five-element voice waveform whose tallest, centre element is a white text caret (I-beam): "say it and it's typed". It sits on a graphite tile with coral-to-rose bars (`#FF9466` → `#FF3D5A`).
- 16 and 32 px PNGs (16@1x, 16@2x, 32@1x) use a simplified master: a caret between two bars, with thicker strokes.
- Menu-bar template glyphs (18 × 18 pt vector SVG, "Render As Template"):
  - `MenuBarIdle`: four bars around the caret.
  - `MenuBarListening`: a filled rounded tile with a caret and two bars knocked out.
  - `MenuBarProcessing`: the bars collapse to dots around the caret. Used for model loading and finishing.
- The HUD's level bars use the same coral gradient.
- Source of truth lives in `design/icon/`. `icons.js` holds the exact Workshop artwork. `export.mjs` writes the SVG masters, and `build.sh` regenerates `Sayso/Resources/Assets.xcassets`. Its PNGs are rasterised at exact size by headless Chrome. Menu-bar glyphs are written as plain paths with no `<mask>`, because the asset-catalog SVG renderer supports only a subset of SVG.

## Alternatives Considered
- **02 Quote** (coral and ink quotation marks on paper): distinctive and strong as a favicon, but it says "words" rather than live voice, and its state glyphs are less clear.
- **03 Live Capsule** (the HUD pill): good continuity with the product, but its bars vanish at small sizes and it reads as a control rather than a brand.
- **04 Wave to Text**: the most literal story, but it turns to mush at 16–32 px, and the white tile disappears on light pages.
- **05 S Wave** (monogram): the strongest pure brand mark, but it says nothing about dictation, and the letter glyph handles states poorly.
- **06 Bubble Caret**: friendly, but it signals chat or messaging, and three dots in a bubble reads as a typing indicator.

## Consequences
- Positive: one mark carries the product promise without using a microphone. It survives 16 px, maps cleanly onto the three menu-bar states, and reuses directly as favicon and extension icon.
- Negative / costs: a waveform on a dark tile is near Apple's Voice Memos. The caret and the symmetric coral treatment are the distinguishing features and must be kept. On macOS 26 the icon is a legacy PNG `AppIcon`, not an Icon Composer `.icon`, so it gets no Liquid Glass layering. Finder shows it normally, without being boxed in.
- Follow-ups:
  - Export favicon / web logo / Chrome extension sizes (16, 32, 48, 128) from `design/icon/svg/` when M3 / M5b start.
  - Consider an Icon Composer `.icon` version for macOS 26 Liquid Glass.

## References
- Workshop: `https://workshop.localhost/sayso/brand/app-icon` (source under `~/Documents/code/workshop/work/sayso/brand/app-icon/`).
- Task: `../tasks/2026-12-07-brand-app-and-menu-bar-icon.md`
- Files: `design/icon/`, `Sayso/Resources/Assets.xcassets/`, `Sayso/App/SaysoApp.swift` (`MenuBarIcon`), `Sayso/App/HUD.swift` (`LevelBars`), `project.yml` (`ASSETCATALOG_COMPILER_APPICON_NAME`).
