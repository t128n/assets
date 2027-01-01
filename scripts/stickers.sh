#!/usr/bin/env bash
# Render the stickers with a cream edge, as transparent PNGs of 512x512: ./scripts/stickers.sh
# Writes stickers/<mood>.png. stickers/stickers.png is the first mood without an edge, for check.sh.
set -euo pipefail

EDGE=16 # pixels at the full render size of 1024
CREAM='#f6ead8'

root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
moods=(thumbs-up wave think facepalm cheer ship-it lgtm on-fire) # the views of stickers.blood, in order

"$root/scripts/render.sh" stickers
for i in "${!moods[@]}"; do
  shot="$work/$i.png"
  if [[ "$i" == 0 ]]; then cp "$root/stickers/stickers.png" "$shot"; else "$root/scripts/render.sh" --out "$shot" stickers "$i"; fi
  magick "$shot" \( -clone 0 -alpha extract -threshold 30% -morphology Dilate "Disk:$EDGE" -blur 0x1.2 \
    -background "$CREAM" -alpha shape \) +swap -compose over -composite -resize 512x512 -strip "PNG32:$root/stickers/${moods[$i]}.png"
done
