#!/usr/bin/env bash
# gates-at-heads.sh -- run upstream's OWN gates (quality_ratchet.py --run) at upstream main and at each open
# pull request head, serially, each in a fresh --no-local clone of a mirror of KJ5HST/methodology fetched from
# GitHub (read only). Fork only. Usage: bash gates-at-heads.sh <output-dir>
set -u
OUT=$1
mkdir -p "$OUT"
rm -f "$OUT/done"
M="$OUT/mirror.git"
[ -d "$M" ] || git clone -q --mirror https://github.com/KJ5HST/methodology.git "$M" || { echo "mirror failed" > "$OUT/done"; exit 2; }
for n in ${HEADS:-main 104 103 102 98 96 99}; do
  if [ "$n" = main ]; then ref=refs/heads/main; else ref=refs/pull/$n/head; fi
  d="$OUT/clone-$n"
  rm -rf "$d"
  git clone -q --no-local "$M" "$d" || { echo "$n clone failed" >> "$OUT/progress"; continue; }
  git -C "$d" fetch -q origin "$ref" && git -C "$d" checkout -q --detach FETCH_HEAD || { echo "$n fetch failed" >> "$OUT/progress"; continue; }
  sha=$(git -C "$d" rev-parse --short=8 HEAD)
  s=$(date -u +%FT%TZ); load=$(sysctl -n vm.loadavg)
  (cd "$d" && python3 starter-kit/quality_ratchet.py --run) > "$OUT/run-$n.txt" 2>&1
  rc=$?
  cp "$d/.quality-gates-results.json" "$OUT/results-$n.json" 2>/dev/null
  clean=$(git -C "$d" status --porcelain | wc -l | tr -d ' ')
  echo "$n $sha exit=$rc start=$s end=$(date -u +%FT%TZ) load=$load dirty_paths_after=$clean" >> "$OUT/progress"
done
echo done > "$OUT/done"
