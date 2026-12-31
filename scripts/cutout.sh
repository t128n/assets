#!/usr/bin/env bash
# Join the three passes of shared/studio.blood into one transparent PNG:
#   ./scripts/cutout.sh <beauty.png> <matte.png> <shadow.png> <out.png>
# Works in linear light: takes the sky out of the edges and lays the shadow under them as black.
set -euo pipefail

SHADOW=1.0 # share of the traced shadow to keep
TOE=20%    # faint outskirts to drop, so the shadow ends inside the frame

beauty="$1" matte="$2" shadow="$3" out="$4"

# Mean linear colour of the top left corner, which only ever shows sky or bare floor.
corner() { magick "$1" -alpha off -colorspace RGB -crop 8x8+0+0 +repage -format "%[fx:mean.$2]" info:; }
sky="$(corner "$matte" g)"
bare="$(corner "$shadow" g)"
r="$(corner "$beauty" r)" g="$(corner "$beauty" g)" b="$(corner "$beauty" b)"

# hole: how much sky shows. cover: final alpha. Colour is (beauty - hole * sky) / cover.
# Where nothing but shadow or sky shows, the colour is black: what is left there is only noise.
# Values are linear but labelled sRGB until the end, or ImageMagick bends the grey channels again.
magick \
  \( "$matte" -alpha off -colorspace RGB -set colorspace sRGB -channel G -separate +channel -evaluate divide "$sky" -clamp -level 0,98.5% -write mpr:hole +delete \) \
  \( "$shadow" -alpha off -colorspace RGB -set colorspace sRGB -channel G -separate +channel -evaluate divide "$bare" -clamp -negate -evaluate subtract "$TOE" -clamp -evaluate multiply "$SHADOW" -negate -write mpr:light +delete \) \
  \( mpr:hole mpr:light -compose multiply -composite -negate -black-threshold 1.2% -write mpr:cover +delete \) \
  \( "$beauty" -alpha off -colorspace RGB -set colorspace sRGB \
     \( mpr:hole \( -clone 0 -evaluate multiply "$r" \) \( -clone 0 -evaluate multiply "$g" \) \( -clone 0 -evaluate multiply "$b" \) -delete 0 -combine -set colorspace sRGB \) \
     -compose MinusSrc -composite -clamp \
     \( mpr:hole -negate -threshold 2% \) -compose multiply -composite \
     \( mpr:cover -evaluate max 0.4% \) -compose DivideSrc -composite -clamp \) \
  -set colorspace RGB -colorspace sRGB \
  mpr:cover -compose CopyAlpha -composite -depth 8 -strip "PNG32:$out"
