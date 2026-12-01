#!/bin/bash
# Builds the preloaded Pharo image (MK baseline already loaded) that fresh_snap.sh runs.
# Rebuild after changing sources: the renderer does this by itself, keyed on the source hash.
set -u
PHARO_DIR=${PHARO_DIR:-/downloads/pharo}
SNAP=${MK_SNAP:-$PHARO_DIR/mk-preloaded}
root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$SNAP" || exit 1
cp "$PHARO_DIR"/Pharo.image "$PHARO_DIR"/Pharo.changes "$SNAP/" || exit 1
cp "$PHARO_DIR"/*.sources "$SNAP/" 2>/dev/null
L=/lib/x86_64-linux-gnu
export FONTCONFIG_FILE=/etc/fonts/fonts.conf
export LD_PRELOAD="$L/libfreetype.so.6:$L/libharfbuzz.so.0:$L/libfontconfig.so.1:$L/libcairo.so.2"
export MK_REPO="$root"
out=$("$PHARO_DIR/pharo" --headless "$SNAP/Pharo.image" st "$root/scripts/save_repo.st" 2>&1)
case "$out" in *MK-LOADED*) echo "snapshot built at $SNAP"; exit 0;; esac
echo "$out" | tail -5 >&2; exit 1
