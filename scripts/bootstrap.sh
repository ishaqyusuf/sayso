#!/bin/zsh
# One-time setup: tools, whisper.cpp framework, and Whisper models.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v xcodegen >/dev/null || brew install xcodegen

WHISPER_TAG="${WHISPER_TAG:-b5907}"
if [[ ! -d Vendor/whisper.xcframework ]]; then
  mkdir -p Vendor && cd Vendor
  curl -fL -C - -o whisper-xcframework.zip \
    "https://github.com/ggml-org/whisper.cpp/releases/download/$WHISPER_TAG/whisper-$WHISPER_TAG-xcframework.zip"
  unzip -q -o whisper-xcframework.zip && mv build-apple/whisper.xcframework . && rm -rf build-apple whisper-xcframework.zip
  cd ..
fi

M="$HOME/Library/Application Support/Sayso/models"; mkdir -p "$M"
for f in ggml-large-v3-turbo-q5_0.bin ggml-base.bin; do
  [[ -f "$M/$f" ]] || curl -fL -C - -o "$M/$f" "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/$f"
done
[[ -f "$M/ggml-silero-v5.1.2.bin" ]] || curl -fL -o "$M/ggml-silero-v5.1.2.bin" \
  "https://huggingface.co/ggml-org/whisper-vad/resolve/main/ggml-silero-v5.1.2.bin"
echo "Ready. Run scripts/run.sh"
