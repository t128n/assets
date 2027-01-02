#!/usr/bin/env bash
# Prepare a Linux machine without a GPU to render, as root on Ubuntu 24.04: ./scripts/setup-linux.sh
# The engine then traces on the CPU. Run it again at any time; what is there already stays.
set -euo pipefail

OPT="$HOME/.local/opt"
WGPU_URL=https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
WGPU_SHA=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a
OIDN_URL=https://github.com/RenderKit/oidn/releases/download/v2.5.1/oidn-2.5.1.x86_64.linux.tar.gz
OIDN_SHA=743c3e2aff8c220d5d70fe6cb970fb3d36f2702d2693c61d1d148e404cf37cd6
MAGICK_TAG=7.1.2-0

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p "$OPT"

fetch() { # <url> <sha256> <file>
  curl -fsSL -o "$3" "$1"
  echo "$2  $3" | sha256sum -c --quiet -
}

apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq clang-19 pkg-config unzip git make gcc g++ webp glslc mesa-vulkan-drivers \
  libavcodec-dev libavformat-dev libavutil-dev libswscale-dev libharfbuzz-dev libfribidi-dev libfreetype-dev libfontconfig-dev \
  libexif-dev libglu1-mesa-dev libicu-dev libcairo2-dev libpng-dev zlib1g-dev libwebp-dev liblcms2-dev \
  libwayland-dev libxcb1-dev libxkbcommon-dev fonts-dejavu-core fonts-liberation >/dev/null

# The engine is written for FFmpeg 7 and later. Ubuntu has version 6, where one callback lacks a `const`.
cat > "$OPT/bloodshot-cc" <<'CC'
#!/bin/sh
exec clang-19 -Wno-incompatible-function-pointer-types -Wno-unused-command-line-argument "$@"
CC
chmod +x "$OPT/bloodshot-cc"

if [[ ! -d "$OPT/wgpu-29/include" ]]; then
  fetch "$WGPU_URL" "$WGPU_SHA" "$work/wgpu.zip"
  unzip -q "$work/wgpu.zip" -d "$OPT/wgpu-29"
fi

if [[ ! -x "$OPT/oidn/bin/oidnDenoise" ]]; then
  fetch "$OIDN_URL" "$OIDN_SHA" "$work/oidn.tar.gz"
  mkdir -p "$OPT/oidn"
  tar -xzf "$work/oidn.tar.gz" -C "$OPT/oidn" --strip-components=1
fi

# Ubuntu has ImageMagick 6, which lacks the `magick` command.
if ! command -v magick >/dev/null; then
  git clone -q --depth 1 -b "$MAGICK_TAG" https://github.com/ImageMagick/ImageMagick "$work/magick"
  (cd "$work/magick" && ./configure --quiet --disable-docs --without-perl --without-magick-plus-plus --without-x --with-webp=yes >/dev/null && make -s -j"$(nproc)" >/dev/null && make -s install >/dev/null)
  ldconfig
fi
echo "Ready. Try ./scripts/render.sh --draft torbit"
