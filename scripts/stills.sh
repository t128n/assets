#!/usr/bin/env bash
# Shoot frames of a built asset and remove their noise: ./scripts/stills.sh <name> <out dir> <f0,f1,...> [engine flags...]
# Writes <out dir>/f<frame>.png. Used by render.sh and animate.sh.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
name="$1" out="$2" frames="$3"
shift 3
cd "$root/.bloodshot"

if [[ "$(uname)" == Darwin ]]; then
  export BLOODSHOT_DENOISE="${BLOODSHOT_DENOISE:-oidn}"
  exec "./target/$name" --stills "$out" --at "$frames" "$@"
fi

# Elsewhere the engine has no OIDN, so its command line tool cleans the finished frames.
"./target/$name" --stills "$out" --at "$frames" "$@"
# It would smear the character's hair, which needs more samples instead.
if grep -q 'bloodshot\.figure\.Figure' "$root/$name/$name.blood"; then exit; fi
denoise="${OIDN_HOME:-$HOME/.local/opt/oidn}/bin/oidnDenoise"
[[ -x "$denoise" ]] || { echo "stills.sh: no OIDN at $denoise, run ./scripts/setup-linux.sh" >&2; exit 1; }
for shot in "$out"/f*.png; do
  magick "$shot" -alpha off -depth 32 -endian LSB "$shot.pfm"
  "$denoise" --ldr "$shot.pfm" --srgb -o "$shot.clean.pfm" >/dev/null
  magick "$shot.clean.pfm" -set colorspace sRGB -depth 8 "PNG24:$shot"
  rm "$shot.pfm" "$shot.clean.pfm"
done
