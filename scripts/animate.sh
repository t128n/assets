#!/usr/bin/env bash
# Render animations as transparent looping WebPs: ./scripts/animate.sh [name...]
# Writes <name>/<name>-hover.webp, or notfound/notfound-loop.webp for the 404 page.
# Frame 0 is the view in <name>.png, so a page can swap one for the other.
set -euo pipefail

FPS=20

root="$(cd "$(dirname "$0")/.." && pwd)"
command -v img2webp >/dev/null || { echo "animate.sh needs libwebp: brew install webp" >&2; exit 1; }

names=("$@")
[[ ${#names[@]} -gt 0 ]] || names=(notfound avatar packy shelves concise torbit handbook rel dep doomlog tabletop tiles theobromine msoutlook radar pele material skills prompts workflows workspace)
# Render two at a time; each one runs this script for itself.
if [[ ${#names[@]} -gt 1 ]]; then
  printf '%s\n' "${names[@]}" | xargs -P 2 -n 1 "$0"
  exit
fi

name="${names[0]}"
views="$("$root/scripts/views.sh" "$name")"
case "$name" in
  notfound) width=704 height=396 spp=48 quality=75 out="$root/notfound/notfound-loop.webp" ;;
  avatar) width=288 height=288 spp=96 quality=80 out="$root/avatar/avatar-hover.webp" ;;
  *) width=192 height=192 spp=96 quality=80 out="$root/$name/$name-hover.webp" ;;
esac
# An asset can loop over its first LOOP views and keep the rest for checking.
loop="$(sed -nE 's/^priv const LOOP: u64 = ([0-9]+)$/\1/p' "$root/$name/$name.blood")"
loop="${loop:-$views}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

"$root/scripts/render.sh" --draft "$name" >/dev/null # builds the scene
picks=""
for pass in 0 1 2; do picks+="$(seq -s, -f 'f%g' $((pass * views)) $((pass * views + loop - 1))),"; picks="${picks//,,/,}"; done
(cd "$root/.bloodshot" && BLOODSHOT_SPP=$spp BLOODSHOT_DENOISE=oidn "./target/$name" --size "$((2 * width))x$((2 * height))" --stills "$work/shots" --at "${picks%,}" >/dev/null)

export root work views width height
seq 0 $((loop - 1)) | xargs -P 4 -I{} bash -euc '
  "$root/scripts/cutout.sh" "$work/shots/f{}.png" "$work/shots/f$(({} + views)).png" "$work/shots/f$(({} + 2 * views)).png" "$work/cut{}.png"
  magick "$work/cut{}.png" -resize "${width}x$height" "$work/small{}.png"'
if [[ "$name" == notfound ]]; then # large and mostly still
  seq 1 $((loop - 1)) | xargs -P 4 -I{} "$root/scripts/hold.sh" "$work/small0.png" "$work/small{}.png" "$work/small{}.png"
fi
frames=()
for ((i = 0; i < loop; i++)); do frames+=(-lossy -q "$quality" -d $((1000 / FPS)) "$work/small$i.png"); done
img2webp -loop 0 "${frames[@]}" -o "$out"
