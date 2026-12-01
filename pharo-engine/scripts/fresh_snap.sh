#!/bin/bash
# usage: scripts/fresh_snap.sh SCRIPT.st  -- runs a script in a throw-away copy of the PRELOADED image
# The preloaded image already has the MK baseline loaded, so scripts skip load_repo.st.
# Build it once per source change with scripts/build_snapshot.sh.
# env: PHARO_DIR (dir with ./pharo and the base image), MK_SNAP (preloaded image dir), MK_REPO (repo root)
PHARO_DIR=${PHARO_DIR:-/downloads/pharo}
SNAP=${MK_SNAP:-$PHARO_DIR/mk-preloaded}
export MK_REPO=${MK_REPO:-$(cd "$(dirname "$0")/.." && pwd)}
T=$(mktemp -d); cp "$SNAP"/Pharo.image "$SNAP"/Pharo.changes "$PHARO_DIR"/*.sources "$T/" 2>/dev/null || cp "$SNAP"/Pharo.image "$SNAP"/Pharo.changes "$T/"
L=/lib/x86_64-linux-gnu
export FONTCONFIG_FILE=/etc/fonts/fonts.conf
export LD_PRELOAD="$L/libfreetype.so.6:$L/libharfbuzz.so.0:$L/libfontconfig.so.1:$L/libcairo.so.2"
cd "$MK_REPO" && "$PHARO_DIR/pharo" --headless "$T/Pharo.image" st "$@"
rc=$?; rm -rf "$T"; exit $rc
