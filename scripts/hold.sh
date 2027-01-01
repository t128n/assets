#!/usr/bin/env bash
# Keep the pixels of the first frame wherever a frame does not visibly change:
#   ./scripts/hold.sh <first.png> <frame.png> <out.png>
# Render noise otherwise flickers in still areas and makes the animation several times larger.
set -euo pipefail

CHANGE=3% # smallest difference in colour or opacity that counts as motion

first="$1" frame="$2" out="$3"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Compared on white and on black, so a change in opacity counts too.
for ground in white black; do
  magick "$first" "$frame" -background "$ground" -alpha remove -alpha off -compose difference -composite \
    -separate -evaluate-sequence max "$work/$ground.png"
done
magick "$work/white.png" "$work/black.png" -compose lighten -composite -threshold "$CHANGE" \
  -morphology Open Disk:1 -morphology Dilate Disk:4 "$work/moving.png"
# ImageMagick masks leave opacity alone, so colour and opacity are joined one after the other.
magick "$first" "$frame" -alpha off "$work/moving.png" -compose over -composite "$work/colour.png"
magick "$first" "$frame" -alpha extract "$work/moving.png" -compose over -composite "$work/cover.png"
magick "$work/colour.png" "$work/cover.png" -alpha off -compose CopyAlpha -composite "PNG32:$out"
