#!/usr/bin/env bash
# Render hover animations as transparent looping WebPs: ./scripts/animate.sh [name...]
# Writes <name>/<name>-hover.webp, or avatar/avatar-spin.webp for the avatar's full turn.
# Frame 0 is the view in <name>.png, so a page can swap one for the other.
set -euo pipefail

FPS=20

root="$(cd "$(dirname "$0")/.." && pwd)"
command -v img2webp >/dev/null || { echo "animate.sh needs libwebp: brew install webp" >&2; exit 1; }

names=("$@")
[[ ${#names[@]} -gt 0 ]] || names=(avatar packy shelves concise torbit)
# Render two at a time; each one runs this script for itself.
if [[ ${#names[@]} -gt 1 ]]; then
  printf '%s\n' "${names[@]}" | xargs -P 2 -n 1 "$0"
  exit
fi

name="${names[0]}"
views="$("$root/scripts/views.sh" "$name")"
case "$name" in
  avatar) size=288 out="$root/avatar/avatar-spin.webp" ;;
  *) size=192 out="$root/$name/$name-hover.webp" ;;
esac
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

"$root/scripts/render.sh" --draft "$name" >/dev/null # builds the scene
picks="$(seq -s, -f 'f%g' 0 $((3 * views - 1)))"
(cd "$root/.bloodshot" && BLOODSHOT_SPP=96 BLOODSHOT_DENOISE=oidn "./target/$name" --size "$((2 * size))x$((2 * size))" --stills "$work/shots" --at "${picks%,}" >/dev/null)

export root work views size
seq 0 $((views - 1)) | xargs -P 4 -I{} bash -euc '
  "$root/scripts/cutout.sh" "$work/shots/f{}.png" "$work/shots/f$(({} + views)).png" "$work/shots/f$(({} + 2 * views)).png" "$work/cut{}.png"
  magick "$work/cut{}.png" -resize "${size}x$size" "$work/small{}.png"'
frames=()
for ((i = 0; i < views; i++)); do frames+=(-lossy -q 80 -d $((1000 / FPS)) "$work/small$i.png"); done
img2webp -loop 0 "${frames[@]}" -o "$out"
