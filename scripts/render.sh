#!/usr/bin/env bash
# Render an asset: ./scripts/render.sh <name> [frame]
# Fetches the pinned Bloodshot checkout and toolchain into .bloodshot/ on first use.
set -euo pipefail

BLOODSHOT_SHA=ab89b2390062b2f85c23098f281615383f7f9995

name="${1:?usage: $0 <name> [frame]}"
frame="${2:-0}"
root="$(cd "$(dirname "$0")/.." && pwd)"
source="$root/$name/$name.blood"
engine="$root/.bloodshot"

[[ -f "$source" ]] || { echo "no such asset: $source" >&2; exit 1; }

if [[ ! -d "$engine/.git" ]]; then
  git init -q "$engine"
  git -C "$engine" remote add origin https://github.com/anomalyco/bloodshot
fi
if [[ "$(git -C "$engine" rev-parse -q --verify HEAD || true)" != "$BLOODSHOT_SHA" ]]; then
  git -C "$engine" fetch -q --depth 1 origin "$BLOODSHOT_SHA"
  git -C "$engine" checkout -q "$BLOODSHOT_SHA"
fi

mkdir -p "$engine/src/examples/studies"
cp "$root"/shared/*.blood "$source" "$engine/src/examples/studies/"

cd "$engine"
./scripts/bloodshot setup
./scripts/bloodshot build "$name"

out="$root/$name/$name.png"
[[ "$frame" == 0 ]] || out="$root/$name/$name-f$frame.png"
BLOODSHOT_DENOISE="${BLOODSHOT_DENOISE:-oidn}" "./target/$name" --still "$out" --at "f$frame"
