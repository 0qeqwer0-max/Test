#!/bin/bash
# Single-command validator. Includes fresh-image startup in wall time.
# Usage: scripts/validate_spec.sh examples/cpp/cpp_review_spec.json
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
if [ "$#" -ne 1 ]; then echo 'usage: scripts/validate_spec.sh path/to/spec.json' >&2; exit 2; fi
log=$(mktemp)
trap 'rm -f "$log"' EXIT
start=$(date +%s%N)
MK_SPEC="$1" "$root/scripts/fresh.sh" "$root/scripts/load_repo.st" "$root/scripts/validate_spec.st" >"$log" 2>&1
rc=$?
cat "$log"
end=$(date +%s%N)
printf 'COMMAND-WALL-TIME %s ms\n' "$(((end-start)/1000000))"
[ "$rc" -eq 0 ] && grep -qx 'SPEC-OK' "$log"
