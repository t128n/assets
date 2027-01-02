#!/usr/bin/env bash
# Run the engine's own tool in its checkout: ./scripts/engine.sh <command> [args...]
# build.sh downloads the checkout on first use.
set -euo pipefail
cd "$(dirname "$0")/../.bloodshot"
[[ "$(uname)" == Darwin ]] || export BLOOD_CC="${BLOOD_CC:-$HOME/.local/opt/bloodshot-cc}" # from setup-linux.sh
exec ./scripts/bloodshot "$@"
