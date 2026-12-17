#!/usr/bin/env bash
# Two scratch clones of one commit, hooks set, a commit-graph written (BL-117 target 1's recipe):
#   $SCRATCH/base/methodology  unpatched
#   $SCRATCH/proto/methodology make_proto.py applied, committed locally in the clone
# Usage: SCRATCH=<dir> REPO=<repo> COMMIT=<sha> setup_clones.sh
set -euo pipefail
: "${SCRATCH:?}" "${REPO:?}" "${COMMIT:?}"
HERE="$(cd "$(dirname "$0")" && pwd)"
for side in base proto; do
    d="$SCRATCH/$side/methodology"
    rm -rf "$SCRATCH/$side"; mkdir -p "$SCRATCH/$side"
    git clone -q --no-local "$REPO" "$d"
    git -C "$d" checkout -q "$COMMIT"
    git -C "$d" config core.hooksPath .githooks
    git -C "$d" config user.name scratch; git -C "$d" config user.email scratch@example.invalid
    git -C "$d" commit-graph write --reachable
done
python3 "$HERE/make_proto.py" "$SCRATCH/proto/methodology"
git -C "$SCRATCH/proto/methodology" diff > "$SCRATCH/proto.patch"
git -C "$SCRATCH/proto/methodology" -c core.hooksPath=/dev/null commit -q -am "prototype: nine suites run once, inside tests.sh"
git -C "$SCRATCH/base/methodology" rev-parse --short=12 HEAD
git -C "$SCRATCH/proto/methodology" rev-parse --short=12 HEAD
wc -l "$SCRATCH/proto.patch"
