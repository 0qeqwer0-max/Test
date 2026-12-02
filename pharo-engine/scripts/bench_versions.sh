#!/bin/bash
# usage: bench.sh VERSION PHARO_DIR RUNS   -> /tmp/bench_VERSION.res  (section seconds per run)
V=$1; export PHARO_DIR=$2; R=$3
cd /tmp/mk-work/pharo-engine; mkdir -p /tmp/benchout
for r in $(seq 1 $R); do
 for x in 23 24 29 39 40 41 42 spec; do
  t=$(date +%s%N)
  if [ $x = spec ]; then
   MK_SPEC=/tmp/mk-work/pharo-engine/examples/python/identity_spec.json MK_OUT=/tmp/benchout/spec_$V.mp4 scripts/fresh_snap.sh scripts/spec_video.st > /tmp/bench_$V.$x.log 2>&1
  else
   MK_SECTION=$x scripts/fresh_snap.sh gallery/mk_gallery.st > /tmp/bench_$V.$x.log 2>&1
  fi
  e=$(date +%s%N)
  ok=$(grep -a -c '^DONE' /tmp/bench_$V.$x.log)
  echo "$V run$r $x $(( (e - t) / 1000000 ))ms ok=$ok" >> /tmp/bench_$V.res
 done
done
echo FIN >> /tmp/bench_$V.res
