#!/bin/zsh
# Regenerates Sayso's icon assets from the vector masters in design/icon.
#   design/icon/build.sh
# 1. export.mjs writes the SVG masters to design/icon/svg/.
# 2. Headless Chrome rasterises each AppIcon PNG at its exact pixel size
#    (the simplified small master for 16 and 32 px files).
# 3. The menu-bar glyph SVGs are copied into template image sets.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=$(cd ../.. && pwd)
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
ASSETS="$ROOT/Sayso/Resources/Assets.xcassets"
ICONSET="$ASSETS/AppIcon.appiconset"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

node export.mjs

# --- AppIcon PNGs --------------------------------------------------------
mkdir -p "$ICONSET"
cat > "$TMP/render.html" <<HTML
<!doctype html><meta charset="utf-8"><body><pre id="out"></pre><script>
const full = $(node -e 'process.stdout.write(JSON.stringify(require("fs").readFileSync("svg/sayso-app-icon.svg","utf8")))');
const small = $(node -e 'process.stdout.write(JSON.stringify(require("fs").readFileSync("svg/sayso-app-icon-small.svg","utf8")))');
const sizes = [16, 32, 64, 128, 256, 512, 1024];
const load = (svg) => new Promise((ok) => { const i = new Image(); i.onload = () => ok(i); i.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg); });
(async () => {
  const res = {};
  for (const px of sizes) {
    const img = await load((px <= 32 ? small : full).replace('width="1024" height="1024"', 'width="' + px + '" height="' + px + '"'));
    const c = document.createElement("canvas"); c.width = px; c.height = px;
    c.getContext("2d").drawImage(img, 0, 0, px, px);
    res[px] = c.toDataURL("image/png").split(",")[1];
  }
  document.getElementById("out").textContent = JSON.stringify(res);
})();
</script>
HTML
"$CHROME" --headless --disable-gpu --virtual-time-budget=5000 --dump-dom "file://$TMP/render.html" 2>/dev/null > "$TMP/dom.html"
python3 - "$TMP/dom.html" "$ICONSET" <<'PY'
import base64, html, json, re, sys
dom, out = sys.argv[1], sys.argv[2]
data = json.loads(html.unescape(re.search(r'<pre id="out">(.*?)</pre>', open(dom).read(), re.S).group(1)))
for px, b64 in data.items():
    open(f"{out}/icon_{px}.png", "wb").write(base64.b64decode(b64))
slots = [(16, 1), (16, 2), (32, 1), (32, 2), (128, 1), (128, 2), (256, 1), (256, 2), (512, 1), (512, 2)]
images = [{"idiom": "mac", "size": f"{s}x{s}", "scale": f"{k}x", "filename": f"icon_{s * k}.png"} for s, k in slots]
json.dump({"images": images, "info": {"author": "xcode", "version": 1}}, open(f"{out}/Contents.json", "w"), indent=2)
print("wrote", len(data), "PNGs to", out)
PY

# --- Menu-bar template glyphs -------------------------------------------
cat > "$ASSETS/Contents.json" <<'JSON'
{
  "info" : { "author" : "xcode", "version" : 1 }
}
JSON
for state in idle listening processing; do
  name="MenuBar${(C)state}"
  set="$ASSETS/$name.imageset"
  mkdir -p "$set"
  cp "svg/menubar-$state.svg" "$set/$name.svg"
  cat > "$set/Contents.json" <<JSON
{
  "images" : [ { "filename" : "$name.svg", "idiom" : "universal" } ],
  "info" : { "author" : "xcode", "version" : 1 },
  "properties" : {
    "preserves-vector-representation" : true,
    "template-rendering-intent" : "template"
  }
}
JSON
done
echo "icon assets updated"
