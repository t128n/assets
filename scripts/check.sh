#!/usr/bin/env bash
# Lint assets and compare fresh renders with the committed images: ./scripts/check.sh [name...]
# Without names it checks every asset. Needs ImageMagick 7.
set -euo pipefail

# Unchanged assets score 77 dB or more. A visible change to a small area falls below 60.
MIN_PSNR=60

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
  tests="$(cd "$root/.bloodshot" && ./scripts/bloodshot test src/examples/studies/body.blood 2>&1)" && echo "ok   skeleton tests" || { echo "$tests" | tail -20 >&2; echo "FAIL skeleton tests" >&2; failed=1; }
  exit "$failed"
fi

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
  # compare exits 1 when the images differ at all, so judge the score instead.
  score="$(magick compare -metric PSNR "$root/$name/$name.png" "$fresh" null: 2>&1 || true)"
  if awk -v s="${score%% *}" -v min="$MIN_PSNR" 'BEGIN { exit !(s == "inf" || s + 0 >= min) }'; then
    echo "ok   $name: lint clean, PSNR ${score%% *} dB"
  else
    fail "$name: $name/$name.png differs from its source (PSNR $score). Compare preview/check-$name.png; if the change is intended, run ./scripts/render.sh $name"
  fi
done
exit "$failed"
