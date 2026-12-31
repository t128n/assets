#!/usr/bin/env bash
# Render the avatar's full turn as a transparent looping WebP: writes avatar/avatar-spin.webp.
# Frame 0 is the view in avatar.png, so a page can swap one for the other on hover.
set -euo pipefail

VIEWS=48 # keep in step with avatar/avatar.blood
SIZE=288
FPS=20

root="$(cd "$(dirname "$0")/.." && pwd)"
command -v img2webp >/dev/null || { echo "spin.sh needs libwebp: brew install webp" >&2; exit 1; }
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

"$root/scripts/render.sh" --draft avatar # builds the scene
picks="$(seq -s, -f 'f%g' 0 $((3 * VIEWS - 1)))"
(cd "$root/.bloodshot" && BLOODSHOT_SPP=96 BLOODSHOT_DENOISE=oidn ./target/avatar --size "$((2 * SIZE))x$((2 * SIZE))" --stills "$work/shots" --at "${picks%,}")

export root work VIEWS SIZE
seq 0 $((VIEWS - 1)) | xargs -P 6 -I{} bash -euc '
  "$root/scripts/cutout.sh" "$work/shots/f{}.png" "$work/shots/f$(({} + VIEWS)).png" "$work/shots/f$(({} + 2 * VIEWS)).png" "$work/cut{}.png"
  magick "$work/cut{}.png" -resize "${SIZE}x$SIZE" "$work/small{}.png"'
frames=()
for ((i = 0; i < VIEWS; i++)); do frames+=(-lossy -q 80 -d $((1000 / FPS)) "$work/small$i.png"); done
img2webp -loop 0 "${frames[@]}" -o "$root/avatar/avatar-spin.webp"
