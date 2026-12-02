#!/bin/bash
cd /tmp/mk-work/pharo-engine; export PHARO_DIR=/tmp/pharo
s=$(date +%s)
for x in 23 24 25 26 27 28 29 39 40 41 42; do
 t=$(date +%s)
 MK_SECTION=$x scripts/fresh_snap.sh gallery/mk_gallery.st > /tmp/gf_$x.log 2>&1
 echo "$x $(( $(date +%s)-t ))s $(grep -a '^DONE\|^ERR' /tmp/gf_$x.log|head -1|cut -c1-80)" >> /tmp/galfast.res
done
echo "TOTAL $(( $(date +%s)-s ))s" >> /tmp/galfast.res
