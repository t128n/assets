#!/usr/bin/env bash
# Export the committed renders at the sizes a website needs: writes web/.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v magick >/dev/null || { echo "web.sh needs ImageMagick 7: brew install imagemagick" >&2; exit 1; }
mkdir -p web

for name in packy shelves concise torbit handbook rel dep doomlog tabletop tiles theobromine msoutlook radar pele material skills prompts workflows workspace; do
  magick "$name/$name.png" -resize 192x192 -quality 88 "web/$name.webp"
  cp "$name/$name-hover.webp" web/
done
magick avatar/avatar.png -resize 288x288 -quality 90 web/avatar.webp
cp avatar/avatar-hover.webp web/
magick favicon/favicon.png -define icon:auto-resize=48,32,16 web/favicon.ico
# iOS paints transparency black, so this one gets a cream ground.
magick favicon/favicon.png -resize 180x180 -background '#f4e8d8' -alpha remove -alpha off -strip web/apple-touch-icon.png
magick card/card.png -quality 90 web/card.jpg
magick cover/cover.png -quality 90 web/cover.jpg
magick notfound/notfound.png -quality 86 web/404.webp
cp notfound/notfound-loop.webp web/404-loop.webp
magick writing/writing.png -quality 86 web/writing.webp
