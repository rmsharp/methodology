#!/usr/bin/env bash
# The serial measurement of the S488 plan. Run it detached (nohup) with a done-file; every step has a hard limit.
# Usage: SCRATCH=<dir> run_all.sh      (SCRATCH holds base/methodology and proto/methodology from setup_clones.sh)
set -uo pipefail
: "${SCRATCH:?}"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$SCRATCH/out"; mkdir -p "$OUT"
lim() { perl -e 'alarm shift; exec @ARGV' "$@"; }
stamp() { echo "$(date -u +%FT%TZ) $* load: $(uptime | sed 's/.*load averages*: //')" >> "$OUT/stamps.txt"; }
stamp stage1-start
lim 2400 python3 "$HERE/time_suites.py" "$SCRATCH/base/methodology" < /dev/null > "$OUT/suite-times-base.txt" 2>&1; echo "stage1 base exit $?" >> "$OUT/stamps.txt"
lim 2400 python3 "$HERE/time_suites.py" "$SCRATCH/proto/methodology" < /dev/null > "$OUT/suite-times-proto.txt" 2>&1; echo "stage1 proto exit $?" >> "$OUT/stamps.txt"
for side in base proto; do
    stamp "ratchet-$side-start"
    ( cd "$SCRATCH/$side/methodology" && lim 4500 python3 starter-kit/quality_ratchet.py --run < /dev/null > "$OUT/ratchet-$side.txt" 2>&1; echo $? > "$OUT/ratchet-$side.exit" )
    stamp "ratchet-$side-end exit $(cat "$OUT/ratchet-$side.exit")"
    cp "$SCRATCH/$side/methodology/.quality-gates-results.json" "$OUT/results-$side.json" 2>/dev/null
done
echo finished > "$OUT/done"
