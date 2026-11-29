#!/bin/bash
# resumable: renders scene mp4s out/sNN.mp4, stops before 95s; re-run until all done
cd /downloads/pharo; start=$(date +%s)
for i in $(seq 1 16); do
  f=out/s$(printf %02d $i).mp4
  [ -f "$f" ] && continue
  [ $(( $(date +%s) - start )) -gt 60 ] && { echo "PAUSE before scene $i"; exit 0; }
  echo "$i 0 1 /downloads/pharo/$f.part.mp4" > job.txt
  ./run.sh mk_job.st 2>&1 | grep -E "JOB-DONE|ERR" | cut -c1-150
  [ -f "$f.part.mp4" ] && mv "$f.part.mp4" "$f"
done; echo ALL-DONE
