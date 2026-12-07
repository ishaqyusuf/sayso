#!/bin/zsh
# Build Sayso, sign it with a stable identity (so macOS keeps the Microphone and
# Accessibility grants between builds), install it to ~/Applications and launch it.
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG="${CONFIG:-Release}"
APP_DEST="$HOME/Applications/Sayso.app"

xcodegen generate --quiet
xcodebuild -project Sayso.xcodeproj -scheme Sayso -configuration "$CONFIG" \
  -derivedDataPath build/app CODE_SIGNING_ALLOWED=NO build | grep -E "error:|BUILD" || true

BUILT="build/app/Build/Products/$CONFIG/Sayso.app"
[[ -d "$BUILT" ]] || { echo "Build failed"; exit 1; }

# Prefer an Apple Development identity; fall back to any valid one; finally ad-hoc.
IDENTITY="${SAYSO_SIGN_IDENTITY:-}"
if [[ -z "$IDENTITY" ]]; then
  IDENTITY=$(security find-identity -v -p codesigning | grep "Apple Development" | head -1 | awk '{print $2}' || true)
fi
if [[ -z "$IDENTITY" ]]; then
  IDENTITY=$(security find-identity -v -p codesigning | grep -E '^\s+[0-9]+\)' | head -1 | awk '{print $2}' || true)
fi
IDENTITY="${IDENTITY:--}"
echo "Signing with: $IDENTITY"

pkill -x Sayso 2>/dev/null || true
mkdir -p "$HOME/Applications"
rm -rf "$APP_DEST"
cp -R "$BUILT" "$APP_DEST"
codesign --force --sign "$IDENTITY" "$APP_DEST/Contents/Frameworks/whisper.framework"
codesign --force --sign "$IDENTITY" "$APP_DEST"
codesign --verify --verbose=1 "$APP_DEST"

open "$APP_DEST"
echo "Sayso launched from $APP_DEST"
