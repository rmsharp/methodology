#!/bin/bash
# Usage: run_suites.sh <scratch-dir> <done-file>   (run under nohup; writes <scratch-dir>/walklog.tsv and suites.out)
# Clones HEAD of the repository this file lives in, writes a commit-graph (the BL-117 target-1 recipe), patches the clone's two
# tools with instrument.py, then runs the three gates serially, each with a hard time limit.
set -u
SCR="$1"; DONE="$2"
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../../.." && pwd)"
rm -rf "$SCR/clone"; mkdir -p "$SCR"
git clone --quiet --no-local "$REPO" "$SCR/clone" || { echo "clone failed" > "$DONE"; exit 1; }
cd "$SCR/clone" || exit 1
git config core.hooksPath .githooks
git commit-graph write --reachable
: > "$SCR/walklog.tsv"
python3 "$HERE/instrument.py" "$SCR/clone" "$SCR/walklog.tsv" || { echo "instrument failed" > "$DONE"; exit 1; }
git -c user.name=x -c user.email=x@x commit -q -am "instrument (scratch)" --no-verify
echo "start $(date -u +%FT%TZ) load $(uptime | sed 's/.*load/load/')" > "$SCR/suites.out"
run() {  # name, hard limit seconds, command...
  local name="$1" lim="$2"; shift 2
  echo "SUITE $name" >> "$SCR/walklog.tsv"
  local t0=$SECONDS
  perl -e 'alarm shift; exec @ARGV' "$lim" "$@" < /dev/null > "$SCR/$name.out" 2>&1
  echo "$name exit $? in $((SECONDS - t0)) s" >> "$SCR/suites.out"
}
run sync-layout-unit-tests 1200 python3 tools/test_sync_layouts.py
run migrate-layout-unit-tests 2400 python3 tools/test_migrate_layout.py
run tests-sh 3000 bash bin/tests.sh
echo "end $(date -u +%FT%TZ)" >> "$SCR/suites.out"
echo finished > "$DONE"
