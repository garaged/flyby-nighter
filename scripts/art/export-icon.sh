#!/bin/bash
set -euo pipefail
if [[ $# -ne 2 ]]; then
    echo "usage: export-icon.sh SOURCE.svg OUTPUT.png" >&2
    exit 2
fi
source_file="$1"
destination="$2"
work="$(mktemp -d "${TMPDIR:-/tmp}/flyby-icon.XXXXXX")"
trap 'rm -rf "$work"' EXIT
# Native macOS export. The SVG has an opaque full-canvas background.
# Use BMP as an intermediate only when the renderer emits an alpha channel.
sips -s format png -z 1024 1024 "$source_file" --out "$work/render.png" >/dev/null
if ! sips -g hasAlpha "$work/render.png" | grep -q 'hasAlpha: no'; then
    sips -s format bmp "$work/render.png" --out "$work/opaque.bmp" >/dev/null
    sips -s format png "$work/opaque.bmp" --out "$work/render.png" >/dev/null
fi
properties="$(sips -g pixelWidth -g pixelHeight -g hasAlpha -g format "$work/render.png")"
for expected in 'pixelWidth: 1024' 'pixelHeight: 1024' 'hasAlpha: no' 'format: png'; do
    if ! grep -Fq "$expected" <<< "$properties"; then
        printf 'Invalid icon export: expected %s\n%s\n' "$expected" "$properties" >&2
        exit 1
    fi
done
cp "$work/render.png" "$destination"
printf 'Generated 1024x1024 opaque app icon: %s\n' "$destination"
