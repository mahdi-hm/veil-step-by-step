#!/bin/sh
# Run every book model through Veil and save what Lean prints to lean/outputs/.
# Usage: lean/check.sh <VEIL_FOLDER>
#   <VEIL_FOLDER> is your checkout of Veil (the folder with lakefile.lean),
#   already built. You can also set VEIL_DIR instead of passing it.
set -u
WS=${1:-${VEIL_DIR:-}}
if [ -z "$WS" ] || [ ! -f "$WS/lakefile.lean" ]; then
  echo "usage: lean/check.sh <VEIL_FOLDER>   (folder that contains lakefile.lean)" >&2
  exit 2
fi
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/.." && pwd)
mkdir -p "$HERE/outputs"
export LEAN_NUM_THREADS=${LEAN_NUM_THREADS:-8}
fail=0
for f in "$HERE"/VeilBook/*.lean; do
  m=$(basename "$f" .lean)
  # `lake lean` (not `lake env lean`) loads the workspace's native libraries, such as cvc5.
  (cd "$WS" && lake lean "$f") > "$HERE/outputs/$m.out" 2>&1
  rc=$?
  # Keep absolute paths out of the saved output: show them relative to the repo.
  sed -i.bak "s#$REPO/##g" "$HERE/outputs/$m.out" && rm -f "$HERE/outputs/$m.out.bak"
  errs=$(grep -c ': error' "$HERE/outputs/$m.out")
  printf '%-16s exit=%s errors=%s\n' "$m" "$rc" "$errs"
  [ "$rc" -eq 0 ] && [ "$errs" -eq 0 ] || fail=1
done
exit $fail
