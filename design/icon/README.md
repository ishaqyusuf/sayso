# Sayso icon sources

Direction **01 Caret Wave** from the Workshop at `https://workshop.localhost/sayso/brand/app-icon`. The decision is in `.brain/decisions/0006-app-and-menu-bar-icon-caret-wave.md`.

- `icons.js`: the exact Workshop artwork as SVG string builders. It holds all six directions; 01 ships.
- `export.mjs`: writes the masters to `svg/`:
  - `sayso-app-icon.svg`: 1024 px canvas.
  - `sayso-app-icon-small.svg`: used for the 16 and 32 px files.
  - `menubar-idle/listening/processing.svg`: 18 pt template glyphs.
- `build.sh`: regenerates `Sayso/Resources/Assets.xcassets`. Headless Chrome rasterises each PNG at its exact size. Run it after changing the art, then `scripts/run.sh`.
- `screenshots/`: verification captures from the installed app.

Web and extension icons should be exported from `svg/` with the same small/full rule. Use the small master at 32 px and below.
