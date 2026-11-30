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
# Render the source with the native macOS SVG renderer, then explicitly
# flatten it into an opaque sRGB bitmap using public CoreGraphics/ImageIO.
sips -s format png -z 1024 1024 "$source_file" --out "$work/source.png" >/dev/null
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mac_sdk="$(xcrun --sdk macosx --show-sdk-path)"
SDKROOT="$mac_sdk" xcrun --sdk macosx swift -sdk "$mac_sdk" "$script_dir/flatten-icon.swift" "$work/source.png" "$work/render.png"
properties="$(sips -g pixelWidth -g pixelHeight -g hasAlpha -g format "$work/render.png")"
for expected in 'pixelWidth: 1024' 'pixelHeight: 1024' 'hasAlpha: no' 'format: png'; do
    if ! grep -Fq "$expected" <<< "$properties"; then
        printf 'Invalid icon export: expected %s\n%s\n' "$expected" "$properties" >&2
        exit 1
    fi
done
if [[ $(od -An -tu1 -j25 -N1 "$work/render.png" | tr -d '[:space:]') != 2 ]]; then
    echo 'Icon must use PNG truecolor RGB (color type 2)' >&2
    exit 1
fi
cp "$work/render.png" "$destination"
printf 'Generated 1024x1024 opaque app icon: %s\n' "$destination"
