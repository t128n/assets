#!/usr/bin/env bash
# Render an asset: ./scripts/render.sh [--draft | --out <file>] <name> [frame]
# --draft writes a fast, noisier render to preview/ and leaves the committed image alone.
# Fetches the pinned Bloodshot checkout and toolchain into .bloodshot/ on first use.
set -euo pipefail

BLOODSHOT_SHA=ab89b2390062b2f85c23098f281615383f7f9995

usage="usage: $0 [--draft | --out <file>] <name> [frame]"
root="$(cd "$(dirname "$0")/.." && pwd)"
draft="" out=""
case "${1:-}" in
  --draft) draft=1; shift ;;
  --out) out="${2:?$usage}"; shift 2 ;;
esac
name="${1:?$usage}"
frame="${2:-0}"
source="$root/$name/$name.blood"
engine="$root/.bloodshot"

[[ -f "$source" ]] || { echo "no such asset: $source" >&2; exit 1; }

suffix=""
[[ "$frame" == 0 ]] || suffix="-f$frame"
if [[ -n "$draft" ]]; then
  export BLOODSHOT_SPP="${BLOODSHOT_SPP:-24}"
  out="$root/preview/$name$suffix.png"
fi
out="${out:-$root/$name/$name$suffix.png}"
mkdir -p "$(dirname "$out")"
out="$(cd "$(dirname "$out")" && pwd)/$(basename "$out")"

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
lockf -k .setup.lock ./scripts/bloodshot setup
./scripts/bloodshot build "$name"

export BLOODSHOT_DENOISE="${BLOODSHOT_DENOISE:-oidn}"
if grep -q 'bloodshot\.studio\.\(pass_at\|film\)' "$source"; then
  # A cutout: join its beauty, matte and shadow passes.
  views="$("$root/scripts/views.sh" "$name")"
  passes="$(mktemp -d)"
  trap 'rm -rf "$passes"' EXIT
  "./target/$name" --stills "$passes/shots" --at "f$frame,f$((frame + views)),f$((frame + 2 * views))"
  "$root/scripts/cutout.sh" "$passes/shots/f$frame.png" "$passes/shots/f$((frame + views)).png" "$passes/shots/f$((frame + 2 * views)).png" "$out"
else
  "./target/$name" --still "$out" --at "f$frame"
fi
