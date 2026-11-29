#!/bin/bash
# usage: ./run.sh FILE.st   (headless Pharo 12 with the lib fixes)
export FONTCONFIG_FILE=/etc/fonts/fonts.conf
L=/lib/x86_64-linux-gnu
export LD_PRELOAD="$L/libfreetype.so.6:$L/libharfbuzz.so.0:$L/libfontconfig.so.1:$L/libcairo.so.2"
cd /downloads/pharo && exec ./pharo --headless Pharo.image st "$@"
