#!/bin/bash
P=${PHARO_DIR:-/tmp/pharo}; S=$P/mk-preloaded; mkdir -p $S; cp $P/Pharo.image $P/Pharo.changes $S/; cp $P/*.sources $S/ 2>/dev/null
L=/lib/x86_64-linux-gnu; export FONTCONFIG_FILE=/etc/fonts/fonts.conf
export LD_PRELOAD="$L/libfreetype.so.6:$L/libharfbuzz.so.0:$L/libfontconfig.so.1:$L/libcairo.so.2"
export MK_REPO=/tmp/mk-work/pharo-engine
s=$(date +%s)
$P/pharo --headless $S/Pharo.image st /tmp/mk-work/pharo-engine/scripts/compat10.st /tmp/mk-work/pharo-engine/scripts/save_repo.st > /tmp/snap10.log 2>&1
echo "done $(( $(date +%s)-s ))s" >> /tmp/snap10.log
