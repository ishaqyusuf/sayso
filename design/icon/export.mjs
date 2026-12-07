// Exports Sayso's icon masters (Workshop pick: 01 Caret Wave).
//   node design/icon/export.mjs   -> writes design/icon/svg/*.svg
// The app-icon artwork comes from icons.js (the exact Workshop source).
// Menu-bar glyphs are re-expressed as plain paths (no <mask>), because the
// asset-catalog SVG renderer only supports a subset of SVG.
import { createRequire } from "node:module";
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const I = createRequire(import.meta.url)("./icons.js");
const out = join(here, "svg");
mkdirSync(out, { recursive: true });

const f = (n) => +n.toFixed(3);

// Capsule (vertical rounded bar) centred on cx, cy.
function capsule(cx, cy, w, h) {
  const r = w / 2, x = cx - r, y = cy - h / 2;
  return `M${f(x)},${f(y + r)}A${r},${r} 0 0 1 ${f(x + w)},${f(y + r)}V${f(y + h - r)}A${r},${r} 0 0 1 ${f(x)},${f(y + h - r)}Z`;
}
function circle(cx, cy, r) {
  return `M${f(cx - r)},${f(cy)}A${r},${r} 0 1 0 ${f(cx + r)},${f(cy)}A${r},${r} 0 1 0 ${f(cx - r)},${f(cy)}Z`;
}
function roundRect(x, y, w, h, r) {
  return `M${f(x + r)},${f(y)}H${f(x + w - r)}A${r},${r} 0 0 1 ${f(x + w)},${f(y + r)}V${f(y + h - r)}A${r},${r} 0 0 1 ${f(x + w - r)},${f(y + h)}H${f(x + r)}A${r},${r} 0 0 1 ${f(x)},${f(y + h - r)}V${f(y + r)}A${r},${r} 0 0 1 ${f(x + r)},${f(y)}Z`;
}
// Text caret (I-beam) as one outline: serifs with round ends joined by a stem.
function caret(cx, top, bottom, stem, serifW, serifH) {
  const r = serifH / 2, L = cx - serifW / 2 + r, R = cx + serifW / 2 - r, s = stem / 2;
  return (
    `M${f(L)},${f(top)}H${f(R)}A${r},${r} 0 0 1 ${f(R)},${f(top + serifH)}H${f(cx + s)}V${f(bottom - serifH)}` +
    `H${f(R)}A${r},${r} 0 0 1 ${f(R)},${f(bottom)}H${f(L)}A${r},${r} 0 0 1 ${f(L)},${f(bottom - serifH)}` +
    `H${f(cx - s)}V${f(top + serifH)}H${f(L)}A${r},${r} 0 0 1 ${f(L)},${f(top)}Z`
  );
}

// Same geometry as icons.js D["01"].glyph, in an 18 x 18 pt template image.
function glyph(state) {
  let d, rule = "nonzero";
  if (state === "listening") {
    rule = "evenodd";
    d = roundRect(0.5, 0.5, 17, 17, 4.5) + capsule(4.6, 9, 2, 7) + capsule(13.4, 9, 2, 7) + caret(9, 3.4, 14.6, 1.7, 4.2, 1.5);
  } else if (state === "processing") {
    d = circle(1.9, 9, 1.05) + circle(5.4, 9, 1.05) + circle(12.6, 9, 1.05) + circle(16.1, 9, 1.05) + caret(9, 1.8, 16.2, 1.7, 4.4, 1.5);
  } else {
    d = capsule(1.9, 9, 1.9, 5.5) + capsule(5.4, 9, 1.9, 9.5) + capsule(12.6, 9, 1.9, 9.5) + capsule(16.1, 9, 1.9, 5.5) + caret(9, 1.8, 16.2, 1.7, 4.4, 1.5);
  }
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 18 18" width="18" height="18"><path fill="#000" fill-rule="${rule}" d="${d}"/></svg>\n`;
}

writeFileSync(join(out, "sayso-app-icon.svg"), I.app("01") + "\n");
writeFileSync(join(out, "sayso-app-icon-small.svg"), I.app("01", { small: true }) + "\n");
for (const s of ["idle", "listening", "processing"]) writeFileSync(join(out, `menubar-${s}.svg`), glyph(s));
console.log("wrote", out);
