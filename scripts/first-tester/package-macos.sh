#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$repo_root"

bundle_root=".build/first-tester"
bundle_dir="$bundle_root/FlybyNighter-first-tester"
manifest_file="$bundle_dir/MANIFEST.md"
handoff_file="$bundle_dir/README-FIRST-TESTER.md"
commit_sha="$(git rev-parse HEAD 2>/dev/null || printf 'unknown')"
generated_at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

printf '==> Preparing Flyby Nighter first-tester bundle\n'
rm -rf "$bundle_dir"
mkdir -p "$bundle_dir"

printf '==> Building macOS executable\n'
swift build --product FlybyNighterApp

binary_path="$(swift build --show-bin-path)/FlybyNighterApp"
if [[ ! -x "$binary_path" ]]; then
  printf 'error: expected executable not found at %s\n' "$binary_path" >&2
  exit 1
fi

cp "$binary_path" "$bundle_dir/FlybyNighterApp"

"$bundle_dir/FlybyNighterApp" --first-tester-manifest "$commit_sha" "$generated_at" > "$manifest_file"

test -s "$manifest_file"
grep -Fq -- "- Commit: $commit_sha" "$manifest_file"
grep -Fq -- "- Validation status: package-script-built-macos-executable" "$manifest_file"

cat > "$handoff_file" <<'HANDOFF'
# Flyby Nighter First-Tester Handoff

Thank you for testing Flyby Nighter.

## Run

From this folder on macOS:

```bash
./FlybyNighterApp
```

The repository workflow can also launch from source:

```bash
make run-macos
make run-macos-reset
make run-macos-muted
```

## What to test

1. Title screen readability.
2. Route selection between Neon Rift and Glass Tide.
3. Move with WASD/arrows, fire with Space, aim with I/J/K/L; verify neutral forward and release fallback.
4. Test attack warnings, gifts, three-hit recovery, streak scoring and both route completions.
5. Reset and muted playtest workflows.
6. Result screen replay/change-route guidance and separate legacy records.

## Feedback template

- Release identity:
- Platform and input mode:
- Route:
- Category: blocker / regression / usability / visual / polish
- Expected behavior:
- Actual behavior:
- Reproduction steps:
- Screenshot or short recording, if helpful:

Do not include secrets, private data, or unrelated logs.
HANDOFF

printf '==> Bundle ready: %s\n' "$bundle_dir"
printf '==> Manifest: %s\n' "$manifest_file"
