#!/bin/bash
# Cut a package out of the build and run the gate against it - the only evidence that has held up on
# this code base. It is not enough to remove the package from a loaded image: every compiled method
# keeps a literal reference to the class object, so the image keeps working and the removal looks free.
# This script builds an image in which the package was never loaded.
#
# usage: scripts/cut_package.sh OUTDIR PKG [PKG ...]
#
# What it does: a detached worktree at fc297dd-or-HEAD, the package dropped from BaselineOfMK and from
# every requires: that names it, a preloaded image built from that baseline, then
#   - the 26-frame 3D gate            (scripts/frame_gate.sh 3d)
#   - the 2D gate on MK_2D_SECTIONS   (scripts/frame_gate.sh 2d)
#   - the suite
# and a comparison against MK_BASE3D / MK_BASE2D when those manifests exist.
#
# env: PHARO_DIR, MK_BASE3D, MK_BASE2D, MK_2D_SECTIONS, MK_GATE_REF (commit, default HEAD)
set -u
out=${1:?usage: cut_package.sh OUTDIR PKG [PKG ...]}
shift
pkgs=${*:?usage: cut_package.sh OUTDIR PKG [PKG ...]}
root=$(cd "$(dirname "$0")/.." && pwd)
repo=$(cd "$root/.." && pwd)
PHARO_DIR=${PHARO_DIR:-/downloads/pharo}
ref=${MK_GATE_REF:-HEAD}
tag=$(echo "$pkgs" | tr ' ' '-')
wt=/tmp/mk-cut-$tag
snap=$PHARO_DIR/snap-cut-$tag
sections=${MK_2D_SECTIONS:-29 34 39 41 21}

rm -rf "$wt" "$out"; mkdir -p "$out"
git -C "$repo" worktree prune
git -C "$repo" worktree add -f --detach "$wt" "$ref" >/dev/null || { echo "CUT-FAIL worktree"; exit 1; }
python3 - "$wt/pharo-engine/src/BaselineOfMK/BaselineOfMK.class.st" $pkgs <<'PY'
import re, sys
path, pkgs = sys.argv[1], sys.argv[2:]
s = open(path).read()
for pkg in pkgs:
    s = re.sub(r"\n\t\t\tpackage: '%s'[^;]*;" % re.escape(pkg), "", s)
    s = re.sub(r"requires: #\([^)]*\)",
               lambda m: "requires: #(" + " ".join(x for x in re.findall(r"'[^']*'", m.group(0)) if x != "'%s'" % pkg) + ")", s)
    s = re.sub(r"(group: 'Core' with: #\()[^)]*\)",
               lambda m: m.group(1) + " ".join(x for x in re.findall(r"'[^']*'", m.group(0)) if x != "'%s'" % pkg) + ")", s)
open(path, "w").write(s)
print("CUT baseline packages left", s.count("package: '"))
PY
MK_REPO=$wt/pharo-engine MK_SNAP=$snap bash "$wt/pharo-engine/scripts/build_snapshot.sh" > "$out/build.log" 2>&1 \
  || { echo "CUT-FAIL snapshot: $(tail -2 "$out/build.log" | tr '\n' ' ')"; exit 1; }
echo "CUT image $snap"

cd "$wt/pharo-engine" || exit 1
MK_SNAP=$snap PHARO_DIR=$PHARO_DIR MK_NATIVE_DIR=$root/native bash scripts/frame_gate.sh 3d "$out/3d" | grep -a '^GATE\|^FRAME'
MK_SNAP=$snap PHARO_DIR=$PHARO_DIR MK_NATIVE_DIR=$root/native bash scripts/frame_gate.sh 2d "$out/2d" $sections | grep -a '^section\|^GATE'
MK_SNAP=$snap PHARO_DIR=$PHARO_DIR MK_NATIVE_DIR=$root/native scripts/fresh_snap.sh scripts/run_tests.st 2>&1 | grep -a '^TESTS\|^FAIL' | head -6

[ -n "${MK_BASE3D:-}" ] && { bash scripts/frame_gate.sh compare "$MK_BASE3D" "$out/3d.manifest" | sed 's/^/3D /'; }
[ -n "${MK_BASE2D:-}" ] && { bash scripts/frame_gate.sh compare "$MK_BASE2D" "$out/2d.manifest" | sed 's/^/2D /'; }
echo "CUT-DONE $tag -> $out"
