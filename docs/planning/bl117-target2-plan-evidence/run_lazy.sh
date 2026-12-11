#!/bin/bash
# Usage: run_lazy.sh <scratch-dir> <done-file> <prototype|baseline>   (run under nohup)
# Same recipe as run_suites.sh (clone, commit-graph, serial gates, hard limits) with the lazy prototype patched in
# (or, for 'baseline', nothing patched), and no instrumentation: it times the gates and records their results.
set -u
SCR="$1"; DONE="$2"; MODE="$3"
HERE="$(cd "$(dirname "$0")" && pwd)"; REPO="$(cd "$HERE/../../.." && pwd)"
rm -rf "$SCR/clone"; mkdir -p "$SCR"
git clone --quiet --no-local "$REPO" "$SCR/clone" || { echo "clone failed" > "$DONE"; exit 1; }
cd "$SCR/clone" || exit 1
git config core.hooksPath .githooks
git commit-graph write --reachable
if [ "$MODE" = prototype ]; then
  python3 "$HERE/lazy_prototype.py" "$SCR/clone" || { echo "patch failed" > "$DONE"; exit 1; }
  git -c user.name=x -c user.email=x@x commit -q -am "lazy prototype (scratch)" --no-verify
fi
echo "start $MODE $(date -u +%FT%TZ) load $(uptime | sed 's/.*load/load/')" > "$SCR/suites.out"
run() {
  local name="$1" lim="$2"; shift 2
  local t0=$SECONDS
  perl -e 'alarm shift; exec @ARGV' "$lim" "$@" < /dev/null > "$SCR/$name.out" 2>&1
  echo "$name exit $? in $((SECONDS - t0)) s" >> "$SCR/suites.out"
}
run sync-layout-unit-tests 1200 python3 tools/test_sync_layouts.py
run migrate-layout-unit-tests 2400 python3 tools/test_migrate_layout.py
run tests-sh 3000 bash bin/tests.sh
echo "end $(date -u +%FT%TZ)" >> "$SCR/suites.out"
echo finished > "$DONE"
