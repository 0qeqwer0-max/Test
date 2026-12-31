#!/bin/bash
# The frame gate: a digest per frame, for the 3D path and for the 2D path, so a change or a cut that
# moves a pixel fails loudly instead of quietly.
#
# usage:
#   scripts/frame_gate.sh 3d OUTDIR                26 reference frames (3D, title, outro)
#   scripts/frame_gate.sh 2d OUTDIR [section ...]  gallery sections drawn to raw canvas bytes
#   scripts/frame_gate.sh spec OUTDIR [spec ...]   the erd, tree, flow and tsql specs, one still per scene
#   scripts/frame_gate.sh job OUTDIR [spec]        the shipped MKSpecRenderJob in sheet mode
#   scripts/frame_gate.sh compare A.manifest B.manifest
#
# 3d  writes <OUTDIR>/<scene>.bgra and <OUTDIR>.manifest (sha256 per frame).
# 2d  writes <OUTDIR>/s<N>-<fraction>.bgra and <OUTDIR>.manifest, one section per Pharo run.
#     Default sections are the ones whose tools the ten-package block would remove: codeTour,
#     terminal, table, flow, diff, charts and widgets (6 7 21 26 28 29 30 31 32 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49).
# compare prints the frames that differ and exits 1 if any do.
#
# env: PHARO_DIR (image dir, default /downloads/pharo), MK_SNAP (preloaded image, default $PHARO_DIR/mk-preloaded),
#      MK_NATIVE_DIR (default the repo's native/), MK_STILL_AT (2d fractions, default 0.35,0.75)
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
PHARO_DIR=${PHARO_DIR:-/downloads/pharo}
MK_SNAP=${MK_SNAP:-$PHARO_DIR/mk-preloaded}
export MK_NATIVE_DIR=${MK_NATIVE_DIR:-$root/native}
export PHARO_DIR MK_SNAP MK_REPO=$root

manifest() { (cd "$1" && sha256sum *.bgra | sort -k2) > "$2"; }

case "${1:-}" in
  3d)
    out=${2:?usage: frame_gate.sh 3d OUTDIR}
    rm -rf "$out"; mkdir -p "$out"
    MK_OUTDIR=$out bash "$root/scripts/fresh_snap.sh" "$root/scripts/frame_gate_3d.st" | grep -a '^GATE\|^FRAME'
    manifest "$out" "$out.manifest"
    echo "GATE-3D manifest $out.manifest frames $(wc -l < "$out.manifest")"
    ;;
  2d)
    out=${2:?usage: frame_gate.sh 2d OUTDIR [section ...]}
    shift 2
    secs=${*:-6 7 21 26 28 29 30 31 32 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49}
    still=${MK_STILL_AT:-0.35,0.75}
    rm -rf "$out"; mkdir -p "$out"
    gal=${MK_GALLERY:-$root/gallery/mk_gallery.st}
    [ -f "$gal" ] || gal=$root/extras/gallery/mk_gallery.st
    for s in $secs; do
      MK_SECTION=$s MK_STILL_AT=$still MKT_OUT="$out/s$s" \
        bash "$root/scripts/fresh_snap.sh" "$gal" 2>&1 | grep -a '^STILL\|^ERR' | sed "s/^/section $s: /"
    done
    manifest "$out" "$out.manifest"
    echo "GATE-2D manifest $out.manifest frames $(wc -l < "$out.manifest")"
    ;;
  spec)
    out=${2:?usage: frame_gate.sh spec OUTDIR [spec ...]}
    shift 2
    specs=${*:-examples/erd/erd_gate_spec.json examples/tree/chapter3_tree_spec.json examples/flow/nested_loop_spec.json examples/tsql/tsql_review_spec.json}
    rm -rf "$out"; mkdir -p "$out"
    # The erd spec writes its layout to /tmp and reads it back on the next run, so a second run would
    # draw the first run's positions. Clear the spec's own scratch files first (docs/FRAME_GATE.md).
    python3 - $specs <<'PY'
import json, os, sys
for p in sys.argv[1:]:
    try:
        d = json.load(open(p))
    except Exception:
        continue
    for k in ('positions', 'pinned'):
        v = d.get(k)
        if isinstance(v, str) and v.startswith('/tmp/') and os.path.exists(v):
            os.remove(v); print('GATE-SPEC-SCRATCH removed', v)
PY
    MK_OUTDIR=$out MK_SPECS=$(echo $specs | tr ' ' ',') \
      bash "$root/scripts/fresh_snap.sh" "$root/scripts/spec_gate.st" | grep -a '^SPEC'
    manifest "$out" "$out.manifest"
    echo "GATE-SPEC manifest $out.manifest frames $(wc -l < "$out.manifest")"
    ;;
  job)
    out=${2:?usage: frame_gate.sh job OUTDIR [spec]}
    sp=${3:-examples/camera/camera_param_spec.json}
    rm -rf "$out"; mkdir -p "$out"
    MK_SPEC=$sp MK_MODE=sheet MK_TARGET=$out MK_W=${MK_W:-960} MK_H=${MK_H:-540} \
      bash "$root/scripts/fresh_snap.sh" "$root/scripts/spec_worker.st" | grep -a '^PROFILE\|WORKER-ERROR'
    manifest "$out" "$out.manifest"
    echo "GATE-JOB manifest $out.manifest frames $(wc -l < "$out.manifest")"
    ;;
  compare)
    a=${2:?usage: frame_gate.sh compare A.manifest B.manifest}
    b=${3:?usage: frame_gate.sh compare A.manifest B.manifest}
    if diff -u "$a" "$b" > /tmp/mk-frame-gate.diff; then
      echo "GATE-SAME $(wc -l < "$a") frames"
    else
      grep -a '^[-+][^-+]' /tmp/mk-frame-gate.diff | sed 's/^/  /'
      echo "GATE-DIFF $(grep -ac '^-[^-]' /tmp/mk-frame-gate.diff) frames differ or are missing; full diff /tmp/mk-frame-gate.diff"
      exit 1
    fi
    ;;
  *)
    sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
    exit 2
    ;;
esac
