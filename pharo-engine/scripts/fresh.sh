#!/bin/bash
# usage: scripts/fresh.sh SCRIPT.st   -- runs a script in a throw-away copy of a Pharo 12 image
# env: PHARO_DIR (dir with ./pharo, Pharo.image, Pharo.changes), MK_REPO (repo root)
PHARO_DIR=${PHARO_DIR:-/downloads/pharo}
export MK_REPO=${MK_REPO:-$(cd "$(dirname "$0")/.." && pwd)}
T=$(mktemp -d); cp "$PHARO_DIR"/Pharo.image "$PHARO_DIR"/Pharo.changes "$PHARO_DIR"/*.sources "$T/"
L=/lib/x86_64-linux-gnu
export FONTCONFIG_FILE=/etc/fonts/fonts.conf
export LD_PRELOAD="$L/libfreetype.so.6:$L/libharfbuzz.so.0:$L/libfontconfig.so.1:$L/libcairo.so.2"
cd "$MK_REPO" && "$PHARO_DIR/pharo" --headless "$T/Pharo.image" st "$@"
rc=$?; rm -rf "$T"; exit $rc
