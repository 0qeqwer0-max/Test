#!/bin/bash
# Builds the preloaded image that has the engine baseline AND the extras loaded, so a run of the
# moved layer does not pay for either load. usage: extras/build_extras_snapshot.sh
# env: PHARO_DIR, MK_SNAP (engine preloaded image, default $PHARO_DIR/mk-preloaded),
#      MK_EXTRAS_SNAP (output, default $PHARO_DIR/mk-extras)
set -u
PHARO_DIR=${PHARO_DIR:-/downloads/pharo}
SNAP=${MK_SNAP:-$PHARO_DIR/mk-preloaded}
OUT=${MK_EXTRAS_SNAP:-$PHARO_DIR/mk-extras}
root=$(cd "$(dirname "$0")/.." && pwd)
[ -f "$SNAP/Pharo.image" ] || { echo "no engine snapshot at $SNAP; run scripts/build_snapshot.sh first" >&2; exit 1; }
rm -rf "$OUT"; mkdir -p "$OUT" || exit 1
cp "$SNAP"/Pharo.image "$SNAP"/Pharo.changes "$OUT/" || exit 1
cp "$PHARO_DIR"/*.sources "$OUT/" 2>/dev/null
L=/lib/x86_64-linux-gnu
export FONTCONFIG_FILE=/etc/fonts/fonts.conf
export LD_PRELOAD="$L/libfreetype.so.6:$L/libharfbuzz.so.0:$L/libfontconfig.so.1:$L/libcairo.so.2"
export MK_REPO="$root"
out=$("$PHARO_DIR/pharo" --headless "$OUT/Pharo.image" st "$root/extras/save_extras.st" 2>&1)
case "$out" in *MK-EXTRAS-LOADED*) echo "extras snapshot built at $OUT"; exit 0;; esac
echo "$out" | tail -5 >&2; exit 1
