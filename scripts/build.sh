#!/usr/bin/env bash
# Build an asset: ./scripts/build.sh <name>. Writes .bloodshot/target/<name>.
# Fetches the pinned Bloodshot checkout and toolchain into .bloodshot/ on first use.
set -euo pipefail

BLOODSHOT_SHA=ab89b2390062b2f85c23098f281615383f7f9995

root="$(cd "$(dirname "$0")/.." && pwd)"
name="${1:?usage: $0 <name>}"
engine="$root/.bloodshot"

if [[ ! -d "$engine/.git" ]]; then
  git init -q "$engine"
  git -C "$engine" remote add origin https://github.com/anomalyco/bloodshot
fi
if [[ "$(git -C "$engine" rev-parse -q --verify HEAD || true)" != "$BLOODSHOT_SHA" ]]; then
  git -C "$engine" fetch -q --depth 1 origin "$BLOODSHOT_SHA"
  git -C "$engine" checkout -q "$BLOODSHOT_SHA"
fi

mkdir -p "$engine/src/examples/studies"
# The engine compiles this whole folder, so refresh every asset, not only the one to render.
# Swap files in whole and only when they changed, so renders can run side by side.
for file in "$root"/*/*.blood; do
  copy="$engine/src/examples/studies/$(basename "$file")"
  cmp -s "$file" "$copy" || { cp "$file" "$copy.$$" && mv "$copy.$$" "$copy"; }
done

cd "$engine"
# Setup refuses to run twice at once, so side-by-side renders take turns.
if command -v lockf >/dev/null; then lock=(lockf -k); else lock=(flock); fi
"${lock[@]}" .setup.lock "$root/scripts/engine.sh" setup
# Nothing to do if the binary is newer than every source.
if [[ ! -x "target/$name" || -n "$(find src -newer "target/$name" -print -quit)" ]]; then
  "$root/scripts/engine.sh" build "$name"
fi
