#!/usr/bin/env bash
# Print the name of every model, one per line: the assets that shared/studio.blood films.
# They all get a hover animation and a place in web/.
set -euo pipefail
cd "$(dirname "$0")/.."
grep -l 'bloodshot\.studio\.film(' */*.blood | xargs -n 1 basename -s .blood
