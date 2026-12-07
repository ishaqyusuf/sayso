/* Sayso icon directions. Pure SVG string builders, usable in the browser
   (window.SaysoIcons) and in Node (module.exports) for production export.
   App icons use Apple's macOS grid: 1024 canvas, 824 body at 100,100,
   continuous-corner (superellipse) mask, soft drop shadow. */
(function (root) {
  "use strict";

  let uidCounter = 0;
  const nextUid = () => "s" + (++uidCounter).toString(36);

  function squirclePath(x, y, w, h, n) {
    n = n || 5;
    const a = w / 2, b = h / 2, cx = x + a, cy = y + b, pts = [];
    const steps = 256;
    for (let i = 0; i < steps; i++) {
      const t = (i / steps) * Math.PI * 2;
      const c = Math.cos(t), s = Math.sin(t);
      const px = cx + a * Math.sign(c) * Math.pow(Math.abs(c), 2 / n);
      const py = cy + b * Math.sign(s) * Math.pow(Math.abs(s), 2 / n);
      pts.push(px.toFixed(2) + "," + py.toFixed(2));
    }
    return "M" + pts.join("L") + "Z";
  }
  const BODY = squirclePath(100, 100, 824, 824);

  // Wrap artwork in the macOS tile: shadow, body fill, artwork, top light, edge.
  function tile(u, opts) {
    const light = !!opts.light;
    return (
      `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">` +
      `<defs>` +
      `<clipPath id="${u}c"><path d="${BODY}"/></clipPath>` +
      `<filter id="${u}sh" x="-10%" y="-10%" width="120%" height="125%"><feDropShadow dx="0" dy="12" stdDeviation="14" flood-color="#000" flood-opacity="${light ? 0.22 : 0.32}"/></filter>` +
      `<linearGradient id="${u}hl" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity="${light ? 0.55 : 0.16}"/><stop offset="0.45" stop-color="#fff" stop-opacity="0"/></linearGradient>` +
      opts.defs +
      `</defs>` +
      `<path d="${BODY}" fill="${opts.fill}" filter="url(#${u}sh)"/>` +
      `<g clip-path="url(#${u}c)">${opts.art}<rect x="100" y="100" width="824" height="824" fill="url(#${u}hl)"/></g>` +
      `<path d="${BODY}" fill="none" stroke="${light ? "rgba(40,30,20,.14)" : "rgba(255,255,255,.10)"}" stroke-width="3"/>` +
      `</svg>`
    );
  }

  const rr = (x, y, w, h, r, fill, extra) =>
    `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${fill || "#000"}"${extra || ""}/>`;
  const vbar = (cx, cy, w, h, fill) => rr(cx - w / 2, cy - h / 2, w, h, w / 2, fill);
  const dot = (cx, cy, r, fill) => `<circle cx="${cx}" cy="${cy}" r="${r}" fill="${fill || "#000"}"/>`;

  // Text caret (I-beam) centred on cx, spanning top..bottom.
  function caret(cx, top, bottom, stem, serifW, serifH, fill) {
    return (
      rr(cx - stem / 2, top + serifH / 2, stem, bottom - top - serifH, Math.min(stem / 2, 2), fill) +
      rr(cx - serifW / 2, top, serifW, serifH, serifH / 2, fill) +
      rr(cx - serifW / 2, bottom - serifH, serifW, serifH, serifH / 2, fill)
    );
  }

  // Heavy closing quote mark (9-shaped comma) with head radius r at cx,cy.
  function comma(cx, cy, r) {
    const p = (x, y) => (cx + x * r).toFixed(1) + "," + (cy + y * r).toFixed(1);
    return (
      `M${p(1, 0)}C${p(1.02, 1.25)} ${p(0.45, 2.25)} ${p(-0.78, 2.78)}` +
      `L${p(-0.98, 2.42)}C${p(-0.4, 2.02)} ${p(-0.08, 1.55)} ${p(0.02, 1.0)}` +
      `A${r} ${r} 0 1 1 ${p(1, 0)}Z`
    );
  }

  // Speech bubble: rounded rect with a tail at bottom-left, as one path.
  function bubble(x0, y0, x1, y1, r, tailStartX, tipX, tipY, tailEndX) {
    const cx = x0 + r, cy = y1 - r;
    const ey = cy + Math.sqrt(Math.max(0, r * r - (tailEndX - cx) * (tailEndX - cx)));
    return (
      `M${x0 + r},${y0}H${x1 - r}A${r} ${r} 0 0 1 ${x1},${y0 + r}V${y1 - r}A${r} ${r} 0 0 1 ${x1 - r},${y1}` +
      `H${tailStartX}L${tipX},${tipY}L${tailEndX},${ey.toFixed(2)}A${r} ${r} 0 0 1 ${x0},${y1 - r}V${y0 + r}A${r} ${r} 0 0 1 ${x0 + r},${y0}Z`
    );
  }

  // Template glyph wrapper: 18x18 pt, black + alpha only.
  const glyphSvg = (inner, defs) =>
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 18 18" width="18" height="18">${defs ? "<defs>" + defs + "</defs>" : ""}${inner}</svg>`;
  // Filled rounded tile with the given artwork knocked out (template "on" state).
  function knockout(u, shape, cut) {
    return glyphSvg(
      `<g mask="url(#${u}m)">${shape}</g>`,
      `<mask id="${u}m" maskUnits="userSpaceOnUse" x="0" y="0" width="18" height="18"><rect width="18" height="18" fill="#fff"/><g fill="#000">${cut}</g></mask>`
    );
  }

  /* ------------------------------------------------------------------ */
  const D = {};

  // 01 — Caret Wave: a voice waveform whose loudest bar is the text caret.
  D["01"] = {
    name: "Caret Wave",
    app(u) {
      const bars = [[-2, 228], [-1, 388], [1, 388], [2, 228]]
        .map(([k, h]) => vbar(512 + k * 112, 512, 68, h, `url(#${u}bar)`)).join("");
      return tile(u, {
        fill: `url(#${u}bg)`,
        defs:
          `<linearGradient id="${u}bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#363948"/><stop offset="1" stop-color="#111218"/></linearGradient>` +
          `<linearGradient id="${u}bar" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff9466"/><stop offset="1" stop-color="#ff3d5a"/></linearGradient>` +
          `<linearGradient id="${u}car" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#dde2ee"/></linearGradient>` +
          `<radialGradient id="${u}glow" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#ff5a4f" stop-opacity=".34"/><stop offset="1" stop-color="#ff5a4f" stop-opacity="0"/></radialGradient>`,
        art:
          `<ellipse cx="512" cy="540" rx="380" ry="300" fill="url(#${u}glow)"/>` + bars +
          caret(512, 244, 780, 54, 152, 46, `url(#${u}car)`),
      });
    },
    small(u) {
      return tile(u, {
        fill: `url(#${u}bg)`,
        defs:
          `<linearGradient id="${u}bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#363948"/><stop offset="1" stop-color="#111218"/></linearGradient>` +
          `<linearGradient id="${u}bar" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff9466"/><stop offset="1" stop-color="#ff3d5a"/></linearGradient>`,
        art:
          vbar(318, 512, 124, 392, `url(#${u}bar)`) + vbar(706, 512, 124, 392, `url(#${u}bar)`) +
          caret(512, 214, 810, 100, 236, 80, "#ffffff"),
      });
    },
    glyph(state, u) {
      if (state === "listening") {
        return knockout(u, rr(0.5, 0.5, 17, 17, 4.5, "#000"),
          vbar(4.6, 9, 2, 7) + vbar(13.4, 9, 2, 7) + caret(9, 3.4, 14.6, 1.7, 4.2, 1.5, "#000"));
      }
      const side = state === "processing"
        ? dot(1.9, 9, 1.05) + dot(5.4, 9, 1.05) + dot(12.6, 9, 1.05) + dot(16.1, 9, 1.05)
        : vbar(1.9, 9, 1.9, 5.5, "#000") + vbar(5.4, 9, 1.9, 9.5, "#000") + vbar(12.6, 9, 1.9, 9.5, "#000") + vbar(16.1, 9, 1.9, 5.5, "#000");
      return glyphSvg(side + caret(9, 1.8, 16.2, 1.7, 4.4, 1.5, "#000"));
    },
  };

  // 02 — Quote: spoken (coral) and typed (ink) closing quotation marks on paper.
  D["02"] = {
    name: "Quote",
    app(u) {
      return tile(u, {
        light: true,
        fill: `url(#${u}bg)`,
        defs:
          `<linearGradient id="${u}bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fffaf2"/><stop offset="1" stop-color="#eee3d2"/></linearGradient>` +
          `<linearGradient id="${u}a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff8a5c"/><stop offset="1" stop-color="#ee3d55"/></linearGradient>` +
          `<linearGradient id="${u}b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#333849"/><stop offset="1" stop-color="#15171f"/></linearGradient>` +
          `<filter id="${u}ds" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="10" stdDeviation="12" flood-color="#5a3a20" flood-opacity=".22"/></filter>`,
        art:
          `<g filter="url(#${u}ds)"><path d="${comma(384, 392, 122)}" fill="url(#${u}a)"/>` +
          `<path d="${comma(648, 392, 122)}" fill="url(#${u}b)"/></g>`,
      });
    },
    glyph(state, u) {
      const marks = `<path d="${comma(5.6, 6.2, 2.75)}"/><path d="${comma(12.2, 6.2, 2.75)}"/>`;
      if (state === "listening") return knockout(u, rr(0.5, 0.5, 17, 17, 4.5, "#000"),
        `<path d="${comma(6.2, 6.6, 2.1)}"/><path d="${comma(11.4, 6.6, 2.1)}"/>`);
      if (state === "processing") return glyphSvg(
        `<g fill="none" stroke="#000" stroke-width="1.15" stroke-linejoin="round"><path d="${comma(5.6, 6.2, 2.45)}"/><path d="${comma(12.2, 6.2, 2.45)}"/></g>`);
      return glyphSvg(`<g fill="#000">${marks}</g>`);
    },
  };

  // 03 — Live Capsule: the floating HUD itself, a dark pill with live bars and text.
  D["03"] = {
    name: "Live Capsule",
    app(u) {
      const hs = [90, 160, 230, 150, 96];
      const bars = hs.map((h, i) => vbar(300 + i * 46, 512, 26, h, "#ff4b55")).join("");
      return tile(u, {
        light: true,
        fill: `url(#${u}bg)`,
        defs:
          `<linearGradient id="${u}bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#e3eaff"/><stop offset="0.55" stop-color="#c3c4ff"/><stop offset="1" stop-color="#a98cf2"/></linearGradient>` +
          `<radialGradient id="${u}spot" cx="0.25" cy="0.2" r="0.6"><stop offset="0" stop-color="#fff" stop-opacity=".7"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>` +
          `<linearGradient id="${u}pill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#34363f"/><stop offset="1" stop-color="#15161b"/></linearGradient>` +
          `<filter id="${u}ps" x="-20%" y="-40%" width="140%" height="200%"><feDropShadow dx="0" dy="22" stdDeviation="26" flood-color="#2b1a66" flood-opacity=".38"/></filter>`,
        art:
          `<rect x="100" y="100" width="824" height="824" fill="url(#${u}spot)"/>` +
          `<g filter="url(#${u}ps)">${rr(200, 392, 624, 240, 120, `url(#${u}pill)`)}</g>` +
          rr(201.5, 393.5, 621, 237, 118.5, "none", ` stroke="rgba(255,255,255,.16)" stroke-width="3"`) +
          bars + rr(548, 492, 170, 40, 20, "#ffffff") + rr(732, 492, 40, 40, 20, "rgba(255,255,255,.4)"),
      });
    },
    small(u) {
      return tile(u, {
        light: true,
        fill: `url(#${u}bg)`,
        defs:
          `<linearGradient id="${u}bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#e3eaff"/><stop offset="0.55" stop-color="#c3c4ff"/><stop offset="1" stop-color="#a98cf2"/></linearGradient>`,
        art:
          rr(150, 352, 724, 320, 160, "#1d1e25") +
          vbar(330, 512, 62, 150, "#ff4b55") + vbar(430, 512, 62, 230, "#ff4b55") + vbar(530, 512, 62, 150, "#ff4b55") +
          rr(600, 482, 170, 60, 30, "#ffffff"),
      });
    },
    glyph(state, u) {
      if (state === "listening") return knockout(u, rr(0.5, 4, 17, 10, 5, "#000"),
        vbar(5, 9, 1.8, 3.6) + vbar(8, 9, 1.8, 5.6) + vbar(11, 9, 1.8, 3.6) + rr(13, 8.1, 2.4, 1.8, 0.9, "#000"));
      const inner = state === "processing"
        ? dot(5.6, 9, 1.05) + dot(9, 9, 1.05) + dot(12.4, 9, 1.05)
        : vbar(5.3, 9, 1.7, 3.2, "#000") + vbar(8.1, 9, 1.7, 5, "#000") + vbar(10.9, 9, 1.7, 3.2, "#000") + rr(12.8, 8.15, 2.4, 1.7, 0.85, "#000");
      return glyphSvg(rr(1.15, 4.65, 15.7, 8.7, 4.35, "none", ` stroke="#000" stroke-width="1.3"`) + inner);
    },
  };

  // 04 — Wave to Text: sound on the left settles into typed lines on the right.
  D["04"] = {
    name: "Wave to Text",
    app(u) {
      const hs = [120, 230, 340, 250, 150, 70];
      const bars = hs.map((h, i) => vbar(232 + i * 60, 512, 36, h, `url(#${u}w)`)).join("");
      return tile(u, {
        light: true,
        fill: `url(#${u}bg)`,
        defs:
          `<linearGradient id="${u}bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#e9edf4"/></linearGradient>` +
          `<linearGradient id="${u}w" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff8f5e"/><stop offset="1" stop-color="#f0405a"/></linearGradient>`,
        art:
          bars +
          rr(586, 404, 236, 40, 20, "#262a36") + rr(586, 492, 196, 40, 20, "#262a36") + rr(586, 580, 120, 40, 20, "#262a36") +
          rr(724, 560, 14, 80, 7, "#f0405a"),
      });
    },
    small(u) {
      return tile(u, {
        light: true,
        fill: `url(#${u}bg)`,
        defs: `<linearGradient id="${u}bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="#e9edf4"/></linearGradient>`,
        art:
          vbar(262, 512, 90, 300, "#f0405a") + vbar(402, 512, 90, 440, "#f0405a") +
          rr(520, 382, 300, 90, 45, "#262a36") + rr(520, 552, 210, 90, 45, "#262a36"),
      });
    },
    glyph(state, u) {
      const lines = rr(9.6, 5, 7.6, 2, 1, "#000") + rr(9.6, 8, 6, 2, 1, "#000") + rr(9.6, 11, 4, 2, 1, "#000");
      if (state === "listening") return knockout(u, rr(0.5, 0.5, 17, 17, 4.5, "#000"),
        vbar(4.2, 9, 1.8, 6) + vbar(7, 9, 1.8, 9) + rr(9.6, 6, 5.4, 1.8, 0.9, "#000") + rr(9.6, 9.1, 4, 1.8, 0.9, "#000"));
      const wave = state === "processing"
        ? dot(1.9, 9, 1.05) + dot(5, 9, 1.05)
        : vbar(1.8, 9, 1.8, 6, "#000") + vbar(4.7, 9, 1.8, 11, "#000") + vbar(7.4, 9, 1.8, 7, "#000");
      return glyphSvg(wave + lines);
    },
  };

  // 05 — S Wave: a monogram S drawn as one smooth sound stroke, with a record dot.
  const S_PATH = "M676,352C640,286 552,262 476,280C394,300 356,366 392,426C428,486 528,494 600,530C676,568 690,650 634,706C574,764 446,760 360,690";
  D["05"] = {
    name: "S Wave",
    app(u) {
      return tile(u, {
        fill: `url(#${u}bg)`,
        defs:
          `<linearGradient id="${u}bg" x1="0" y1="0" x2="0.6" y2="1"><stop offset="0" stop-color="#14a594"/><stop offset="1" stop-color="#0a3d5c"/></linearGradient>` +
          `<filter id="${u}ds" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="12" stdDeviation="14" flood-color="#021c2a" flood-opacity=".4"/></filter>`,
        art:
          `<g filter="url(#${u}ds)"><path d="${S_PATH}" fill="none" stroke="#ffffff" stroke-width="104" stroke-linecap="round"/>` +
          dot(724, 708, 58, "#ff6a55") + `</g>`,
      });
    },
    glyph(state, u) {
      const s = `<path d="M12.1,4.6C11.2,3.1 9.4,2.6 7.8,3.1C6.1,3.6 5.5,5.1 6.3,6.3C7.1,7.5 9.2,7.8 10.6,8.6C12.1,9.5 12.3,11.3 11.1,12.4C9.9,13.6 7.3,13.5 5.6,12" fill="none" stroke="#000" stroke-width="${state === "processing" ? 1.5 : 1.9}" stroke-linecap="round"${state === "processing" ? ' stroke-dasharray="2.2 1.8"' : ""}/>`;
      if (state === "listening") return knockout(u, dot(9, 9, 8.5),
        `<g transform="translate(9 9) scale(.78) translate(-8.9 -8.3)"><path d="M12.1,4.6C11.2,3.1 9.4,2.6 7.8,3.1C6.1,3.6 5.5,5.1 6.3,6.3C7.1,7.5 9.2,7.8 10.6,8.6C12.1,9.5 12.3,11.3 11.1,12.4C9.9,13.6 7.3,13.5 5.6,12" fill="none" stroke="#000" stroke-width="2.2" stroke-linecap="round"/></g>`);
      return glyphSvg(s + dot(14.3, 13.4, 1.6));
    },
  };

  // 06 — Bubble Caret: a speech bubble holding a typed line and a live caret.
  D["06"] = {
    name: "Bubble Caret",
    app(u) {
      return tile(u, {
        fill: `url(#${u}bg)`,
        defs:
          `<linearGradient id="${u}bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffa14f"/><stop offset="1" stop-color="#f2416b"/></linearGradient>` +
          `<filter id="${u}ds" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="16" stdDeviation="18" flood-color="#7a1030" flood-opacity=".3"/></filter>`,
        art:
          `<g filter="url(#${u}ds)"><path d="${bubble(214, 262, 810, 690, 132, 420, 286, 820, 330)}" fill="#ffffff"/></g>` +
          rr(318, 398, 388, 52, 26, "#2a2e3b") + rr(318, 494, 190, 52, 26, "#2a2e3b") +
          caret(566, 462, 578, 26, 78, 24, "#f2416b"),
      });
    },
    small(u) {
      return tile(u, {
        fill: `url(#${u}bg)`,
        defs: `<linearGradient id="${u}bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffa14f"/><stop offset="1" stop-color="#f2416b"/></linearGradient>`,
        art:
          `<path d="${bubble(170, 220, 854, 700, 150, 430, 250, 860, 300)}" fill="#ffffff"/>` +
          rr(300, 418, 270, 96, 48, "#2a2e3b") + rr(616, 340, 60, 252, 30, "#f2416b"),
      });
    },
    glyph(state, u) {
      const shape = bubble(1.4, 2.2, 16.6, 12.6, 3.4, 7.4, 4.1, 16.2, 4.9);
      if (state === "listening") return knockout(u, `<path d="${bubble(0.8, 1.6, 17.2, 13.2, 3.8, 7.6, 4, 17, 5)}" fill="#000"/>`,
        rr(4.4, 6.4, 5, 1.8, 0.9, "#000") + caret(11.6, 4.2, 10.6, 1.4, 3.2, 1.2, "#000"));
      const inner = state === "processing"
        ? dot(5.6, 7.4, 1.05) + dot(9, 7.4, 1.05) + dot(12.4, 7.4, 1.05)
        : rr(4.5, 6.5, 4.6, 1.7, 0.85, "#000") + caret(11.6, 4.6, 10.2, 1.4, 3, 1.2, "#000");
      return glyphSvg(`<path d="${shape}" fill="none" stroke="#000" stroke-width="1.3" stroke-linejoin="round"/>` + inner);
    },
  };

  const KEYS = Object.keys(D);
  const api = {
    KEYS,
    body: BODY,
    name: (k) => D[k].name,
    hasSmall: (k) => !!D[k].small,
    app: (k, opts) => {
      const u = nextUid();
      return opts && opts.small && D[k].small ? D[k].small(u) : D[k].app(u);
    },
    glyph: (k, state) => D[k].glyph(state, nextUid()),
  };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else root.SaysoIcons = api;
})(typeof window !== "undefined" ? window : globalThis);
