#!/usr/bin/env bash
# Print how many views a cutout has: ./scripts/views.sh <name>
# The asset sets VIEWS itself, or it is a model and takes the count from shared/studio.blood.
set -euo pipefail
cd "$(dirname "$0")/.."
sed -nE 's/^(priv|pub) const VIEWS: u64 = ([0-9]+)$/\2/p' "$1/$1.blood" shared/studio.blood | head -1
