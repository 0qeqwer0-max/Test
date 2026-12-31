#!/bin/bash
# usage: scripts/run_gallery.sh [section ...]   (default: all 1..54 and 99); one section at a time, Pharo runs must not overlap
cd "$(dirname "$0")/.."
secs=${@:-$(seq 1 54) 99}
for s in $secs; do
  r=$(MK_SECTION=$s scripts/fresh.sh $( [ -f gallery/mk_gallery.st ] && echo gallery/mk_gallery.st || echo extras/gallery/mk_gallery.st ) 2>&1 | grep -a "^DONE\|^ERR" | head -1)
  echo "section $s: ${r:-NO-OUTPUT}"
done
