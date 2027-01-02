#!/usr/bin/env bash
# Render an asset: ./scripts/render.sh [--draft | --out <file>] <name> [frame]
# --draft writes a fast, noisier render to preview/ and leaves the committed image alone.
set -euo pipefail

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

"$root/scripts/build.sh" "$name"

passes="$(mktemp -d)"
trap 'rm -rf "$passes"' EXIT
if grep -q 'bloodshot\.studio\.\(pass_at\|film\)' "$source"; then
  # A cutout: join its beauty, matte and shadow passes.
  views="$("$root/scripts/views.sh" "$name")"
  "$root/scripts/stills.sh" "$name" "$passes" "f$frame,f$((frame + views)),f$((frame + 2 * views))"
  "$root/scripts/cutout.sh" "$passes/f$frame.png" "$passes/f$((frame + views)).png" "$passes/f$((frame + 2 * views)).png" "$out"
else
  "$root/scripts/stills.sh" "$name" "$passes" "f$frame"
  mv "$passes/f$frame.png" "$out"
fi
