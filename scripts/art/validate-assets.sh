#!/bin/bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
icon=Apps/FlybyNighterMobile/Assets.xcassets/AppIcon.appiconset/AppIcon.png
catalog=Apps/FlybyNighterMobile/Assets.xcassets/AppIcon.appiconset/Contents.json
shasum -a 256 -c scripts/art/AppIcon.sha256
properties="$(sips -g pixelWidth -g pixelHeight -g hasAlpha -g format "$icon")"
for expected in 'pixelWidth: 1024' 'pixelHeight: 1024' 'hasAlpha: no' 'format: png'; do
    grep -Fq "$expected" <<< "$properties" || { printf 'Invalid icon: expected %s\n%s\n' "$expected" "$properties" >&2; exit 1; }
done
[[ $(od -An -tu1 -j24 -N1 "$icon" | tr -d '[:space:]') == 8 ]]
[[ $(od -An -tu1 -j25 -N1 "$icon" | tr -d '[:space:]') == 2 ]]
grep -Fq '"filename": "AppIcon.png"' "$catalog"
grep -Fq '"size": "1024x1024"' "$catalog"
printf 'Original app icon integrity and RGB dimensions verified.\n'
