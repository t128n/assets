#!/usr/bin/env bash
# Lint assets and compare fresh renders with the committed images: ./scripts/check.sh [name...]
# Without names it checks every asset. Needs ImageMagick 7.
set -euo pipefail

# Largest difference allowed between the average colours of any two blocks of 8x8 pixels. The same
# source rendered on a Mac and on Linux stays below 1%, and a spot 12 pixels wide or a shift by one
# pixel exceeds 10%.
MAX_CHANGE=3

root="$(cd "$(dirname "$0")/.." && pwd)"
command -v magick >/dev/null || { echo "check.sh needs ImageMagick 7: brew install imagemagick" >&2; exit 1; }

names=("$@")
if [[ ${#names[@]} == 0 ]]; then
  for source in "$root"/*/*.blood; do
    name="$(basename "$source" .blood)"
    [[ "$(basename "$(dirname "$source")")" != "$name" ]] || names+=("$name")
  done
fi

# The first render downloads the engine, which must not happen several times at once.
[[ -d "$root/.bloodshot/.toolchain" ]] || "$root/scripts/render.sh" --draft "${names[0]}" >/dev/null

# Check several assets side by side; each one runs this script for itself.
JOBS=3
if [[ ${#names[@]} -gt 1 ]]; then
  failed=0
  printf '%s\n' "${names[@]}" | xargs -P "$JOBS" -n 1 "$0" || failed=1
  tests="$("$root/scripts/engine.sh" test src/examples/studies/body.blood 2>&1)" && echo "ok   skeleton tests" || { echo "$tests" | tail -20 >&2; echo "FAIL skeleton tests" >&2; failed=1; }
  exit "$failed"
fi

# Largest block difference between two images in percent, on white and on black so opacity counts too.
change() { # <a.png> <b.png>
  [[ "$(magick identify -format %wx%h "$1")" == "$(magick identify -format %wx%h "$2")" ]] || { echo 100; return; }
  local ground
  for ground in white black; do
    magick "$1" "$2" -background "$ground" -alpha remove -alpha off -scale 12.5% -compose difference -composite \
      -separate -evaluate-sequence max -format '%[fx:100*maxima]\n' info:
  done | sort -g | tail -1
}

failed=0
fail() { echo "FAIL $1" >&2; failed=1; }

for name in "${names[@]}"; do
  fresh="$root/preview/check-$name.png"
  log="$root/preview/check-$name.log"
  mkdir -p "$root/preview"
  if ! "$root/scripts/render.sh" --out "$fresh" "$name" >"$log" 2>&1; then
    tail -20 "$log" >&2
    fail "$name: build or render"
    continue
  fi
  if ! (cd "$root/.bloodshot" && "./target/$name" --lint) >"$log" 2>&1 || ! grep -q '^CLEAN' "$log"; then
    tail -20 "$log" >&2
    fail "$name: lint"
    continue
  fi
  score="$(change "$root/$name/$name.png" "$fresh")"
  if awk -v s="$score" -v max="$MAX_CHANGE" 'BEGIN { exit !(s <= max) }'; then
    echo "ok   $name: lint clean, largest change $score%"
  else
    fail "$name: $name/$name.png differs from its source (by $score%). Compare preview/check-$name.png; if the change is intended, run ./scripts/render.sh $name"
  fi
done
exit "$failed"
