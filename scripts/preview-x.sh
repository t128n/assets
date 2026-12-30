#!/usr/bin/env bash
# Mock up a header on an X profile: ./scripts/preview-x.sh [header.png] [avatar.png]
# Writes preview/x.png. Crop and avatar position follow X's desktop layout in dark mode.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
header="${1:-$root/header/header.png}"
avatar="${2:-$root/portrait/portrait.png}"
mkdir -p "$root/preview"

magick "$header" -resize 1500x -gravity center -crop 1245x500+0+0 +repage \
  -background black -gravity north -extent 1245x625 \
  \( "$avatar" -resize '250x250^' -gravity center -extent 250x250 \
     \( -size 250x250 xc:black -fill white -draw 'circle 125,125 125,3' \) \
     -alpha off -compose CopyOpacity -composite \) \
  -gravity northwest -compose over -geometry +24+375 -composite "$root/preview/x.png"
echo "wrote $root/preview/x.png"
